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
