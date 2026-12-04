//
//  ProfileView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI

struct ProfileView: View {

    @Environment(AuthManager.self) var authManager
    @Environment(ExpenseManager.self) var expenseManager

    // Monthly budget, saved on the phone (0 means no budget)
    @AppStorage("monthlyBudget") private var monthlyBudget: Double = 0
    // What is typed in the budget field, it's saved while typing
    @State private var budgetText: String = ""
    @FocusState private var budgetFocused: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 6) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 70))
                            .foregroundStyle(.tint)
                        Text("Rafael Eskinazi")
                            .font(.title2)
                            .bold()
                        Text("Z23346103")
                            .foregroundStyle(.secondary)
                        Text(authManager.userEmail ?? "")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }

                Section {
                    HStack {
                        Text("Monthly budget")
                        Spacer()
                        Text("$")
                            .foregroundStyle(.secondary)
                        TextField("0", text: $budgetText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: 100)
                            .focused($budgetFocused)
                            .accessibilityIdentifier("budgetField")
                    }
                } header: {
                    Text("Budget")
                } footer: {
                    Text("The Expenses tab shows how much is left this month. Leave it at $0 to turn it off.")
                }

                Section {
                    LabeledContent("Expenses saved", value: "\(expenseManager.expenses.count)")
                }

                Section {
                    Button("Log Out", role: .destructive) {
                        authManager.signOut()
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("logOutButton")
                }
            }
            .navigationTitle("Profile")
            .onAppear {
                budgetText = monthlyBudget > 0 ? String(format: "%g", monthlyBudget) : ""
            }
            .onChange(of: budgetText) {
                monthlyBudget = Double(budgetText.replacingOccurrences(of: ",", with: ".")) ?? 0
            }
            .toolbar {
                // The number pad doesn't have a return key
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        budgetFocused = false
                    }
                }
            }
        }
    }
}

#Preview {
    ProfileView()
        .environment(AuthManager(isMocked: true))
        .environment(ExpenseManager(isMocked: true))
}
