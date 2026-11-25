//
//  Expense.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI

enum Category: String, CaseIterable, Identifiable, Codable {
    case food = "Food"
    case transport = "Transport"
    case school = "School"
    case shopping = "Shopping"
    case bills = "Bills"
    case other = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .school: return "book.fill"
        case .shopping: return "bag.fill"
        case .bills: return "bolt.fill"
        case .other: return "square.grid.2x2.fill"
        }
    }

    var color: Color {
        switch self {
        case .food: return .orange
        case .transport: return .blue
        case .school: return .purple
        case .shopping: return .pink
        case .bills: return .yellow
        case .other: return .gray
        }
    }
}

// One expense, each one is a document in the "expenses" collection
struct Expense: Identifiable, Codable, Hashable {
    let id: String
    let userId: String
    var merchant: String
    var amount: Double
    var category: Category
    var date: Date
    var receiptImage: Data?   // compressed JPEG of the receipt photo
    let createdAt: Date
}

// Mocked expenses for the previews
extension Expense {
    static let mockedExpenses: [Expense] = [
        Expense(id: "1", userId: "mockedUser", merchant: "Publix", amount: 23.48, category: .food, date: .now, receiptImage: nil, createdAt: .now),
        Expense(id: "2", userId: "mockedUser", merchant: "FAU Bookstore", amount: 64.99, category: .school, date: .now.addingTimeInterval(-86400), receiptImage: nil, createdAt: .now),
        Expense(id: "3", userId: "mockedUser", merchant: "Shell", amount: 38.10, category: .transport, date: .now.addingTimeInterval(-2 * 86400), receiptImage: nil, createdAt: .now),
        Expense(id: "4", userId: "mockedUser", merchant: "Chipotle", amount: 12.75, category: .food, date: .now.addingTimeInterval(-3 * 86400), receiptImage: nil, createdAt: .now)
    ]
}
