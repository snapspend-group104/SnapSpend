//
//  AssistantView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 12/3/26.
//

import SwiftUI

struct AssistantMessage: Identifiable {
    enum Role { case user, assistant }

    let id = UUID()
    let role: Role
    let text: String
    var toolsUsed: [String] = []
}

// "Ask" tab: chat with the AI about your own expenses (FAU Trussed AI + tool calls)
struct AssistantView: View {

    @Environment(ExpenseManager.self) var expenseManager
    @Environment(AuthManager.self) var authManager
    @AppStorage("monthlyBudget") private var monthlyBudget: Double = 0

    @State private var messages: [AssistantMessage] = []
    @State private var draft: String = ""
    @State private var isThinking: Bool = false
    @State private var status: String = "Thinking..."
    @State private var errorMessage: String?
    @FocusState private var inputFocused: Bool

    private let suggestions = [
        "How much did I spend this month?",
        "Am I on track with my budget?",
        "Give me 3 tips to spend less",
        "How much is my food spending in euros?"
    ]

    private let client = TrussedClient()
    private let maxToolRounds = 4

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            if messages.isEmpty {
                                intro
                            }
                            ForEach(messages) { message in
                                MessageRow(message: message)
                                    .id(message.id)
                            }
                            if isThinking {
                                HStack(spacing: 8) {
                                    ProgressView()
                                    Text(status)
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(12)
                                .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
                                .id("thinking")
                            }
                            if let errorMessage {
                                Label(errorMessage, systemImage: "exclamationmark.triangle")
                                    .font(.footnote)
                                    .foregroundStyle(.red)
                            }
                        }
                        .padding()
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: messages.count) {
                        withAnimation { proxy.scrollTo(messages.last?.id, anchor: .bottom) }
                    }
                    .onChange(of: isThinking) {
                        if isThinking { withAnimation { proxy.scrollTo("thinking", anchor: .bottom) } }
                    }
                }

                Divider()
                inputBar
            }
            .navigationTitle("Ask SnapSpend")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        messages = []
                        errorMessage = nil
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }
                    .disabled(messages.isEmpty || isThinking)
                    .accessibilityLabel("New chat")
                }
            }
        }
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: "sparkles")
                .font(.system(size: 40))
                .foregroundStyle(.tint)
            Text("Ask about your spending")
                .font(.title2.bold())
            Text("The AI reads your real expenses and budget from the app and can convert currencies. It runs on the FAU Trussed AI gateway (\(TrussedClient.model)).")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ForEach(suggestions, id: \.self) { suggestion in
                Button {
                    send(suggestion)
                } label: {
                    Text(suggestion)
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.accentColor.opacity(0.12)))
                }
                .accessibilityIdentifier("suggestion\(suggestions.firstIndex(of: suggestion) ?? 0)")
            }
        }
        .padding(.vertical, 20)
    }

    private var inputBar: some View {
        HStack(alignment: .bottom, spacing: 10) {
            TextField("Ask about your expenses", text: $draft, axis: .vertical)
                .lineLimit(1 ... 4)
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
                .focused($inputFocused)
                .accessibilityIdentifier("askField")

            Button {
                send(draft)
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 32))
            }
            .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty || isThinking)
            .accessibilityIdentifier("askSendButton")
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }

    private func send(_ text: String) {
        let question = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty, !isThinking else { return }
        draft = ""
        inputFocused = false
        errorMessage = nil
        messages.append(AssistantMessage(role: .user, text: question))

        Task {
            await answer()
        }
    }

    // Agent loop: the model can ask for tools, the app runs them and sends the results back
    private func answer() async {
        isThinking = true
        status = "Thinking..."
        defer { isThinking = false }

        let tools = AssistantTools(expenses: expenseManager.expenses, monthlyBudget: monthlyBudget)
        var apiMessages: [[String: Any]] = [
            ["role": "system", "content": AssistantTools.systemPrompt(userName: authManager.userEmail ?? "the user")]
        ]
        for message in messages {
            apiMessages.append(["role": message.role == .user ? "user" : "assistant", "content": message.text])
        }

        var toolsUsed: [String] = []
        do {
            for round in 0 ... maxToolRounds {
                let turn = try await client.complete(messages: apiMessages, tools: round < maxToolRounds ? AssistantTools.definitions : nil)

                if !turn.toolCalls.isEmpty && round < maxToolRounds {
                    apiMessages.append(["role": "assistant", "content": turn.text ?? NSNull(), "tool_calls": turn.toolCalls.map(\.raw)])
                    for call in turn.toolCalls {
                        let label = AssistantTools.label(for: call)
                        status = label + "..."
                        let result = await tools.run(call)
                        toolsUsed.append(label)
                        apiMessages.append(["role": "tool", "tool_call_id": call.id, "name": call.name, "content": result])
                    }
                    status = "Thinking..."
                    continue
                }

                let text = turn.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                guard !text.isEmpty else { throw TrussedClient.TrussedError.badResponse }
                messages.append(AssistantMessage(role: .assistant, text: text, toolsUsed: toolsUsed))
                return
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct MessageRow: View {
    let message: AssistantMessage

    var body: some View {
        if message.role == .user {
            HStack {
                Spacer(minLength: 50)
                Text(message.text)
                    .padding(12)
                    .foregroundStyle(.white)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.accentColor))
            }
        } else {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(message.toolsUsed, id: \.self) { tool in
                    Label(tool, systemImage: "wrench.and.screwdriver")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color(.tertiarySystemFill)))
                }
                Text((try? AttributedString(markdown: message.text, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(message.text))
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
                    .accessibilityIdentifier("assistantAnswer")
            }
            .padding(.trailing, 30)
        }
    }
}

#Preview {
    AssistantView()
        .environment(ExpenseManager(isMocked: true))
        .environment(AuthManager(isMocked: true))
}
