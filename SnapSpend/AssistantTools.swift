//
//  AssistantTools.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 12/3/26.
//

import Foundation

// The tools the AI can call. Two of them read the user's own expenses from the app,
// the other one gets a live exchange rate from the Frankfurter API.
struct AssistantTools {

    let expenses: [Expense]
    let monthlyBudget: Double

    static func systemPrompt(userName: String) -> String {
        """
        You are the assistant inside SnapSpend, an expense tracker app made by Rafael Eskinazi for FAU (COP 4655). \
        You are talking to the user \(userName). Today is \(Date.now.formatted(date: .complete, time: .omitted)).
        Always use the tools to get the user's real expenses, budget and exchange rates. Never make up numbers.
        All amounts in the app are in US dollars. Keep answers short (under 120 words), friendly and clear, \
        use a short list when you give several items. When you give saving tips, base them on the user's real categories and stores.
        """
    }

    static let definitions: [[String: Any]] = [
        [
            "type": "function",
            "function": [
                "name": "get_expenses",
                "description": "Returns the user's saved expenses (store, amount in USD, category, date). Can filter by category, month and store name.",
                "parameters": [
                    "type": "object",
                    "properties": [
                        "category": ["type": "string", "enum": Category.allCases.map(\.rawValue), "description": "Only this category"],
                        "month": ["type": "string", "description": "Month as YYYY-MM, for example 2026-12. Leave empty for all months."],
                        "store": ["type": "string", "description": "Part of the store name, for example Chipotle"]
                    ],
                    "required": []
                ]
            ]
        ],
        [
            "type": "function",
            "function": [
                "name": "get_month_summary",
                "description": "This month's total, the total by category, the monthly budget, how much is left and the days left in the month.",
                "parameters": ["type": "object", "properties": [:], "required": []]
            ]
        ],
        [
            "type": "function",
            "function": [
                "name": "convert_currency",
                "description": "Converts an amount between currencies with today's exchange rate (Frankfurter API).",
                "parameters": [
                    "type": "object",
                    "properties": [
                        "amount": ["type": "number"],
                        "from": ["type": "string", "description": "3 letter code, for example USD"],
                        "to": ["type": "string", "description": "3 letter code, for example EUR"]
                    ],
                    "required": ["amount", "from", "to"]
                ]
            ]
        ]
    ]

    // Short text shown in the chat while a tool runs
    static func label(for call: TrussedClient.ToolCall) -> String {
        switch call.name {
        case "get_expenses":
            var parts: [String] = []
            if let category = call.arguments["category"] as? String { parts.append(category) }
            if let store = call.arguments["store"] as? String { parts.append(store) }
            return parts.isEmpty ? "Read your expenses" : "Read your expenses (\(parts.joined(separator: ", ")))"
        case "get_month_summary":
            return "Checked this month and your budget"
        case "convert_currency":
            let from = (call.arguments["from"] as? String ?? "").uppercased()
            let to = (call.arguments["to"] as? String ?? "").uppercased()
            return "Converted \(from) to \(to) (Frankfurter)"
        default:
            return call.name
        }
    }

    func run(_ call: TrussedClient.ToolCall) async -> String {
        switch call.name {
        case "get_expenses":
            return getExpenses(call.arguments)
        case "get_month_summary":
            return monthSummary()
        case "convert_currency":
            return await convertCurrency(call.arguments)
        default:
            return json(["error": "Unknown tool \(call.name)"])
        }
    }

    private func getExpenses(_ arguments: [String: Any]) -> String {
        let monthFormat = DateFormatter()
        monthFormat.dateFormat = "yyyy-MM"

        var list = expenses
        if let category = arguments["category"] as? String, !category.isEmpty {
            list = list.filter { $0.category.rawValue.lowercased() == category.lowercased() }
        }
        if let month = arguments["month"] as? String, !month.isEmpty {
            list = list.filter { monthFormat.string(from: $0.date) == month }
        }
        if let store = arguments["store"] as? String, !store.isEmpty {
            list = list.filter { $0.merchant.localizedCaseInsensitiveContains(store) }
        }

        let items: [[String: Any]] = list.prefix(50).map { expense in
            var item: [String: Any] = [
                "store": expense.merchant,
                "amount_usd": expense.amount,
                "category": expense.category.rawValue,
                "date": expense.date.formatted(date: .abbreviated, time: .omitted)
            ]
            if let original = expense.originalAmount, let code = expense.originalCurrency {
                item["paid"] = "\(original) \(code)"
            }
            return item
        }
        let total = list.reduce(0) { $0 + $1.amount }
        return json(["count": list.count, "total_usd": (total * 100).rounded() / 100, "expenses": items])
    }

    private func monthSummary() -> String {
        let thisMonth = expenses.filter { Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .month) }
        let total = thisMonth.reduce(0) { $0 + $1.amount }

        var byCategory: [String: Double] = [:]
        for expense in thisMonth {
            byCategory[expense.category.rawValue, default: 0] += expense.amount
        }

        let calendar = Calendar.current
        let daysInMonth = calendar.range(of: .day, in: .month, for: .now)?.count ?? 30
        let daysLeft = daysInMonth - calendar.component(.day, from: .now)

        var result: [String: Any] = [
            "month": Date.now.formatted(.dateTime.month(.wide).year()),
            "total_usd": (total * 100).rounded() / 100,
            "number_of_expenses": thisMonth.count,
            "by_category_usd": byCategory.mapValues { ($0 * 100).rounded() / 100 },
            "days_left_in_month": daysLeft
        ]
        if monthlyBudget > 0 {
            result["monthly_budget_usd"] = monthlyBudget
            result["left_usd"] = ((monthlyBudget - total) * 100).rounded() / 100
        } else {
            result["monthly_budget_usd"] = "not set"
        }
        return json(result)
    }

    private func convertCurrency(_ arguments: [String: Any]) async -> String {
        let amount = (arguments["amount"] as? NSNumber)?.doubleValue ?? Double(arguments["amount"] as? String ?? "") ?? 0
        let from = (arguments["from"] as? String ?? "USD").uppercased()
        let to = (arguments["to"] as? String ?? "USD").uppercased()
        do {
            let converted = try await CurrencyService.convert(amount, from: from, to: to)
            return json(["amount": amount, "from": from, "to": to, "converted": converted, "source": "Frankfurter API, today's rate"])
        } catch {
            return json(["error": error.localizedDescription])
        }
    }

    private func json(_ object: [String: Any]) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys]) else { return "{}" }
        return String(decoding: data, as: UTF8.self)
    }
}
