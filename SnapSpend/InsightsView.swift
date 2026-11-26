//
//  InsightsView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI

// The chart and the budget are planned for Sprint 2, for now it shows the totals by category
struct InsightsView: View {

    @Environment(ExpenseManager.self) var expenseManager

    private var totalsByCategory: [(category: Category, total: Double)] {
        Category.allCases
            .map { category in
                (category, expenseManager.thisMonthExpenses.filter { $0.category == category }.reduce(0) { $0 + $1.amount })
            }
            .filter { $0.total > 0 }
            .sorted { $0.total > $1.total }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("\(Date.now.formatted(.dateTime.month(.wide))) by category") {
                    if totalsByCategory.isEmpty {
                        Text("No expenses this month")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(totalsByCategory, id: \.category) { item in
                        HStack {
                            Label(item.category.rawValue, systemImage: item.category.icon)
                                .foregroundStyle(item.category.color)
                            Spacer()
                            Text(item.total, format: .currency(code: "USD"))
                                .bold()
                        }
                    }
                }
            }
            .navigationTitle("Insights")
        }
    }
}

#Preview {
    InsightsView()
        .environment(ExpenseManager(isMocked: true))
}
