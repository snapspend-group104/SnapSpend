//
//  MainTabView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI

struct MainTabView: View {

    @Environment(AuthManager.self) var authManager

    // One manager for the whole app, the tabs share it
    @State private var expenseManager: ExpenseManager

    init(isMocked: Bool = false) {
        expenseManager = ExpenseManager(isMocked: isMocked)
    }

    var body: some View {
        TabView {
            ExpensesView()
                .tabItem {
                    Label("Expenses", systemImage: "list.bullet.rectangle")
                }

            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "chart.pie")
                }

            AssistantView()
                .tabItem {
                    Label("Ask", systemImage: "sparkles")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
        }
        .environment(expenseManager)
        .onAppear {
            if let userId = authManager.userId {
                expenseManager.listen(userId: userId)
            }
        }
    }
}

#Preview {
    MainTabView(isMocked: true)
        .environment(AuthManager(isMocked: true))
}
