//
//  TrussedClient.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 12/3/26.
//

import Foundation

// Calls the FAU Trussed AI gateway (OpenAI style chat completions), like in Lab 7.
// The key comes from Config/Secrets.xcconfig through Info.plist, it is never in the code or in GitHub.
struct TrussedClient {

    static let endpoint = URL(string: "https://trussed.eng.fau.edu/provider/generic/chat/completions")!

    enum TrussedError: LocalizedError {
        case missingKey
        case badResponse
        case http(Int, String)

        var errorDescription: String? {
            switch self {
            case .missingKey: return "No Trussed API key. Add it to Config/Secrets.xcconfig (see the README)."
            case .badResponse: return "The AI returned an answer the app couldn't read."
            case .http(let status, let body): return "Trussed error \(status): \(body.prefix(200))"
            }
        }
    }

    // A tool the model asked the app to run
    struct ToolCall {
        let id: String
        let name: String
        let arguments: [String: Any]
        let raw: [String: Any]
    }

    struct Turn {
        let text: String?
        let toolCalls: [ToolCall]
    }

    static var apiKey: String? {
        infoValue("TRUSSED_API_KEY")
    }

    static var model: String {
        infoValue("TRUSSED_MODEL") ?? "gpt-5.6-luna"
    }

    private static func infoValue(_ name: String) -> String? {
        guard let value = Bundle.main.object(forInfoDictionaryKey: name) as? String else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty || trimmed.hasPrefix("$(") ? nil : trimmed
    }

    func complete(messages: [[String: Any]], tools: [[String: Any]]?) async throws -> Turn {
        guard let key = Self.apiKey else { throw TrussedError.missingKey }

        var request = URLRequest(url: Self.endpoint, timeoutInterval: 90)
        request.httpMethod = "POST"
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var body: [String: Any] = ["model": Self.model, "messages": messages]
        if let tools {
            body["tools"] = tools
            body["tool_choice"] = "auto"
        }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        // The gateway sometimes answers with a provider timeout, trying again a moment later works (from Lab 7)
        var (data, response) = try await URLSession.shared.data(for: request)
        for attempt in 1 ... 2 {
            guard let http = response as? HTTPURLResponse, Self.isTemporaryError(http.statusCode, data) else { break }
            try await Task.sleep(for: .seconds(Double(attempt)))
            (data, response) = try await URLSession.shared.data(for: request)
        }

        guard let http = response as? HTTPURLResponse else { throw TrussedError.badResponse }
        guard (200 ... 299).contains(http.statusCode) else {
            throw TrussedError.http(http.statusCode, String(data: data, encoding: .utf8) ?? "")
        }
        return try Self.parse(data)
    }

    static func isTemporaryError(_ status: Int, _ data: Data) -> Bool {
        if [502, 503, 504].contains(status) { return true }
        let text = String(data: data, encoding: .utf8) ?? ""
        return (status == 400 || status == 500) && text.contains("TC_PROVIDER_ERROR") && text.localizedCaseInsensitiveContains("timeout")
    }

    static func parse(_ data: Data) throws -> Turn {
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = root["choices"] as? [[String: Any]],
              let message = choices.first?["message"] as? [String: Any] else {
            throw TrussedError.badResponse
        }

        var text = message["content"] as? String
        if text == nil, let parts = message["content"] as? [[String: Any]] {
            text = parts.compactMap { $0["text"] as? String }.joined()
        }

        var calls: [ToolCall] = []
        for var item in message["tool_calls"] as? [[String: Any]] ?? [] {
            guard var function = item["function"] as? [String: Any],
                  let name = function["name"] as? String else { continue }

            var arguments: [String: Any] = [:]
            if let string = function["arguments"] as? String, let json = string.data(using: .utf8) {
                arguments = (try? JSONSerialization.jsonObject(with: json) as? [String: Any]) ?? [:]
            } else if let object = function["arguments"] as? [String: Any] {
                arguments = object
                function["arguments"] = String(decoding: try JSONSerialization.data(withJSONObject: object), as: UTF8.self)
                item["function"] = function
            }

            let id = item["id"] as? String ?? "call_\(UUID().uuidString.prefix(8))"
            item["id"] = id
            if item["type"] == nil { item["type"] = "function" }
            calls.append(ToolCall(id: id, name: name, arguments: arguments, raw: item))
        }
        return Turn(text: text, toolCalls: calls)
    }
}
