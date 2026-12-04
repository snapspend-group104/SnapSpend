//
//  ExpenseManager.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import Foundation
import FirebaseFirestore

@Observable
class ExpenseManager {

    // Expenses of the logged in user, newest first
    var expenses: [Expense] = []

    // Expenses of the current month
    var thisMonthExpenses: [Expense] {
        expenses.filter { Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .month) }
    }

    var thisMonthTotal: Double {
        thisMonthExpenses.reduce(0) { $0 + $1.amount }
    }

    private let isMocked: Bool
    private var listener: ListenerRegistration?

    init(isMocked: Bool = false) {
        self.isMocked = isMocked
        if isMocked {
            expenses = Expense.mockedExpenses
        }
    }

    deinit {
        listener?.remove()
    }

    private var dataBase: Firestore {
        Firestore.firestore()
    }

    // Listens to the expenses of one user, the closure runs again every time something changes
    func listen(userId: String) {
        guard !isMocked else { return }
        listener?.remove()

        listener = dataBase.collection("expenses")
            .whereField("userId", isEqualTo: userId)
            .addSnapshotListener { querySnapshot, error in
                guard let documents = querySnapshot?.documents else {
                    print("Error fetching expenses: \(String(describing: error))")
                    return
                }

                let expenses = documents.compactMap { document in
                    do {
                        return try document.data(as: Expense.self)
                    } catch {
                        print("Error decoding expense: \(error)")
                        return nil
                    }
                }

                // Sorted here so Firestore doesn't need an index for userId + date
                self.expenses = expenses.sorted(by: { $0.date > $1.date })
            }
    }

    func addExpense(_ expense: Expense) {
        if isMocked {
            expenses.insert(expense, at: 0)
            return
        }

        do {
            try dataBase.collection("expenses").document(expense.id).setData(from: expense)
        } catch {
            print("Error saving expense: \(error)")
        }
    }

    // Same document id, so setData replaces the old expense
    func updateExpense(_ expense: Expense) {
        if isMocked {
            if let index = expenses.firstIndex(where: { $0.id == expense.id }) {
                expenses[index] = expense
            }
            return
        }

        do {
            try dataBase.collection("expenses").document(expense.id).setData(from: expense)
        } catch {
            print("Error updating expense: \(error)")
        }
    }

    func deleteExpense(_ expense: Expense) {
        if isMocked {
            expenses.removeAll { $0.id == expense.id }
            return
        }

        dataBase.collection("expenses").document(expense.id).delete { error in
            if let error {
                print("Error deleting expense: \(error)")
            }
        }
    }
}
