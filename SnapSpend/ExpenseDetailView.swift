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

    // The expense that was tapped in the list
    let expense: Expense

    // Shows the alert to confirm deleting
    @State private var showDeleteAlert: Bool = false
    // Shows the edit sheet
    @State private var showEdit: Bool = false

    // The latest version of the expense, so the screen updates after editing it
    private var current: Expense {
        expenseManager.expenses.first { $0.id == expense.id } ?? expense
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let data = current.receiptImage, let image = UIImage(data: data) {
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

                Text(current.amount, format: .currency(code: "USD"))
                    .font(.system(size: 40, weight: .bold, design: .rounded))

                VStack(alignment: .leading, spacing: 10) {
                    LabeledContent("Merchant", value: current.merchant)
                    LabeledContent("Category") {
                        Label(current.category.rawValue, systemImage: current.category.icon)
                            .foregroundStyle(current.category.color)
                    }
                    LabeledContent("Date", value: current.date.formatted(date: .long, time: .omitted))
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
        .navigationTitle(current.merchant)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button("Edit") {
                showEdit = true
            }
            .accessibilityIdentifier("editExpenseButton")
        }
        .sheet(isPresented: $showEdit) {
            AddExpenseView(expenseToEdit: current)
        }
        .alert("Delete this expense?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                expenseManager.deleteExpense(current)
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
