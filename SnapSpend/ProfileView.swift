//
//  ProfileView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI

struct ProfileView: View {

    @Environment(AuthManager.self) var authManager
    @Environment(ExpenseManager.self) var expenseManager

    // Monthly budget, saved on the phone (0 means no budget)
    @AppStorage("monthlyBudget") private var monthlyBudget: Double = 0

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 6) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 70))
                            .foregroundStyle(.tint)
                        Text("Rafael Eskinazi")
                            .font(.title2)
                            .bold()
                        Text("Z23346103")
                            .foregroundStyle(.secondary)
                        Text(authManager.userEmail ?? "")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }

                Section {
                    HStack {
                        Text("Monthly budget")
                        Spacer()
                        TextField("No budget", value: $monthlyBudget, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .accessibilityIdentifier("budgetField")
                    }
                } header: {
                    Text("Budget")
                } footer: {
                    Text("The Expenses tab shows how much is left this month. Leave it at $0 to turn it off.")
                }

                Section {
                    LabeledContent("Expenses saved", value: "\(expenseManager.expenses.count)")
                }

                Section {
                    Button("Log Out", role: .destructive) {
                        authManager.signOut()
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("logOutButton")
                }
            }
            .navigationTitle("Profile")
        }
    }
}

#Preview {
    ProfileView()
        .environment(AuthManager(isMocked: true))
        .environment(ExpenseManager(isMocked: true))
}
