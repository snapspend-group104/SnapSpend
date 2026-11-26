//
//  ExpenseDetailView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI

struct ExpenseDetailView: View {

    @Environment(ExpenseManager.self) var expenseManager
    @Environment(\.dismiss) private var dismiss

    let expense: Expense

    // Shows the alert to confirm deleting
    @State private var showDeleteAlert: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let data = expense.receiptImage, let image = UIImage(data: data) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .accessibilityIdentifier("receiptImage")
                } else {
                    ContentUnavailableView("No receipt photo", systemImage: "photo")
                        .frame(height: 160)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
                }

                Text(expense.amount, format: .currency(code: "USD"))
                    .font(.system(size: 40, weight: .bold, design: .rounded))

                VStack(alignment: .leading, spacing: 10) {
                    LabeledContent("Merchant", value: expense.merchant)
                    LabeledContent("Category") {
                        Label(expense.category.rawValue, systemImage: expense.category.icon)
                            .foregroundStyle(expense.category.color)
                    }
                    LabeledContent("Date", value: expense.date.formatted(date: .long, time: .omitted))
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))

                Button(role: .destructive) {
                    showDeleteAlert = true
                } label: {
                    Text("Delete Expense")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .accessibilityIdentifier("deleteExpenseButton")
            }
            .padding()
        }
        .navigationTitle(expense.merchant)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete this expense?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                expenseManager.deleteExpense(expense)
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        }
    }
}

#Preview {
    NavigationStack {
        ExpenseDetailView(expense: Expense.mockedExpenses[0])
            .environment(ExpenseManager(isMocked: true))
    }
}
