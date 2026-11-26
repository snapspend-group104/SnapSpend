//
//  AddExpenseView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI

struct AddExpenseView: View {

    @Environment(AuthManager.self) var authManager
    @Environment(ExpenseManager.self) var expenseManager
    @Environment(\.dismiss) private var dismiss


    @State private var amountText: String = ""
    @State private var merchant: String = ""
    @State private var category: Category = .food
    @State private var date: Date = .now

    private var amount: Double? {
        Double(amountText.replacingOccurrences(of: ",", with: "."))
    }

    private var canSave: Bool {
        amount != nil && !merchant.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    HStack {
                        Text("$")
                            .foregroundStyle(.secondary)
                        TextField("Amount", text: $amountText)
                            .keyboardType(.decimalPad)
                            .accessibilityIdentifier("amountField")
                    }
                    TextField("Merchant", text: $merchant)
                        .accessibilityIdentifier("merchantField")
                    Picker("Category", selection: $category) {
                        ForEach(Category.allCases) { category in
                            Label(category.rawValue, systemImage: category.icon).tag(category)
                        }
                    }
                    .accessibilityIdentifier("categoryPicker")
                    DatePicker("Date", selection: $date, in: ...Date.now, displayedComponents: .date)
                }
            }
            .navigationTitle("New Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .bold()
                    .disabled(!canSave)
                    .accessibilityIdentifier("saveExpenseButton")
                }
            }
        }
    }

    private func save() {
        guard let amount, let userId = authManager.userId else { return }

        let expense = Expense(
            id: UUID().uuidString,
            userId: userId,
            merchant: merchant.trimmingCharacters(in: .whitespaces),
            amount: amount,
            category: category,
            date: date,
            receiptImage: nil,
            createdAt: .now
        )
        expenseManager.addExpense(expense)
        dismiss()
    }
}

#Preview {
    AddExpenseView()
        .environment(AuthManager(isMocked: true))
        .environment(ExpenseManager(isMocked: true))
}
