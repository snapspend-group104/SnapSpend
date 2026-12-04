//
//  InsightsView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI
import Charts

// This month's spending by category, as a donut chart and a list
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

    private var monthName: String {
        Date.now.formatted(.dateTime.month(.wide))
    }

    var body: some View {
        NavigationStack {
            List {
                if totalsByCategory.isEmpty {
                    ContentUnavailableView("No expenses this month", systemImage: "chart.pie", description: Text("Add an expense and your spending by category will show up here."))
                } else {
                    Section {
                        chart
                            .frame(height: 260)
                            .padding(.vertical, 8)
                    }

                    Section("\(monthName) by category") {
                        ForEach(totalsByCategory, id: \.category) { item in
                            HStack {
                                Label(item.category.rawValue, systemImage: item.category.icon)
                                    .foregroundStyle(item.category.color)
                                Spacer()
                                VStack(alignment: .trailing) {
                                    Text(item.total, format: .currency(code: "USD"))
                                        .bold()
                                    Text(item.total / expenseManager.thisMonthTotal, format: .percent.precision(.fractionLength(0)))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Insights")
        }
    }

    private var chart: some View {
        Chart(totalsByCategory, id: \.category) { item in
            SectorMark(
                angle: .value("Total", item.total),
                innerRadius: .ratio(0.62),
                angularInset: 2
            )
            .cornerRadius(4)
            .foregroundStyle(item.category.color.gradient)
        }
        .chartBackground { proxy in
            // The month total in the middle of the donut
            GeometryReader { geometry in
                if let frame = proxy.plotFrame {
                    let rect = geometry[frame]
                    VStack(spacing: 2) {
                        Text(monthName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(expenseManager.thisMonthTotal, format: .currency(code: "USD"))
                            .font(.title2.bold())
                    }
                    .position(x: rect.midX, y: rect.midY)
                }
            }
        }
        .accessibilityIdentifier("spendingChart")
    }
}

#Preview {
    InsightsView()
        .environment(ExpenseManager(isMocked: true))
}
