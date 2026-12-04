//
//  ExpensesView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI

struct ExpensesView: View {

    @Environment(ExpenseManager.self) var expenseManager

    // Shows the Add Expense sheet
    @State private var showAddExpense: Bool = false

    // Search by store and filter by category
    @State private var searchText: String = ""
    @State private var categoryFilter: Category?

    private var filteredExpenses: [Expense] {
        expenseManager.expenses.filter { expense in
            (categoryFilter == nil || expense.category == categoryFilter)
                && (searchText.isEmpty || expense.merchant.localizedCaseInsensitiveContains(searchText))
        }
    }

    private var isFiltering: Bool {
        !searchText.isEmpty || categoryFilter != nil
    }

    // Set in the Profile tab
    @AppStorage("monthlyBudget") private var monthlyBudget: Double = 0

    private var budgetUsed: Double {
        expenseManager.thisMonthTotal / monthlyBudget
    }

    // Green while there is room, orange after 80%, red when it's over
    private var budgetColor: Color {
        if budgetUsed > 1 { return .red }
        if budgetUsed > 0.8 { return .orange }
        return .green
    }

    var body: some View {
        NavigationStack {
            List {
                // This month's total at the top
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(Date.now.formatted(.dateTime.month(.wide))) total")
                            .foregroundStyle(.secondary)
                        Text(expenseManager.thisMonthTotal, format: .currency(code: "USD"))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .accessibilityIdentifier("monthTotal")
                        Text("\(expenseManager.thisMonthExpenses.count) expenses this month")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        if monthlyBudget > 0 {
                            budgetBar
                                .padding(.top, 8)
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section(isFiltering ? "Results" : "Recent") {
                    if expenseManager.expenses.isEmpty {
                        ContentUnavailableView("No expenses yet", systemImage: "doc.text.viewfinder", description: Text("Tap + to snap your first receipt."))
                    } else if filteredExpenses.isEmpty {
                        ContentUnavailableView.search(text: searchText)
                    }

                    ForEach(filteredExpenses) { expense in
                        NavigationLink(value: expense) {
                            ExpenseRow(expense: expense)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            expenseManager.deleteExpense(filteredExpenses[index])
                        }
                    }
                }
            }
            .navigationTitle("Expenses")
            .searchable(text: $searchText, prompt: "Search stores")
            .navigationDestination(for: Expense.self) { expense in
                ExpenseDetailView(expense: expense)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker("Category", selection: $categoryFilter) {
                            Text("All categories").tag(Category?.none)
                            ForEach(Category.allCases) { category in
                                Label(category.rawValue, systemImage: category.icon).tag(Category?.some(category))
                            }
                        }
                    } label: {
                        Image(systemName: categoryFilter == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
                    }
                    .accessibilityIdentifier("filterButton")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddExpense = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityIdentifier("addExpenseButton")
                }
            }
            .sheet(isPresented: $showAddExpense) {
                AddExpenseView()
            }
        }
    }

    private var budgetBar: some View {
        VStack(alignment: .leading, spacing: 4) {
            ProgressView(value: min(budgetUsed, 1))
                .tint(budgetColor)

            let left = monthlyBudget - expenseManager.thisMonthTotal
            HStack {
                if left >= 0 {
                    Text("\(left.formatted(.currency(code: "USD"))) left")
                } else {
                    Text("\((-left).formatted(.currency(code: "USD"))) over budget")
                        .foregroundStyle(.red)
                }
                Spacer()
                Text("of \(monthlyBudget.formatted(.currency(code: "USD")))")
                    .foregroundStyle(.secondary)
            }
            .font(.caption.bold())
            .accessibilityIdentifier("budgetText")
        }
    }
}

// Row for one expense in the list
struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 12) {
            // Receipt thumbnail, or the category icon if there is no photo
            if let data = expense.receiptImage, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                Image(systemName: expense.category.icon)
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(RoundedRectangle(cornerRadius: 8).fill(expense.category.color.gradient))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.merchant)
                    .font(.headline)
                Text("\(expense.category.rawValue) · \(expense.date.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(expense.amount, format: .currency(code: "USD"))
                .bold()
        }
    }
}

#Preview {
    ExpensesView()
        .environment(ExpenseManager(isMocked: true))
        .environment(AuthManager(isMocked: true))
}
