//
//  SnapSpendApp.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI
import FirebaseCore

@main
struct SnapSpendApp: App {

    @State private var authManager: AuthManager

    init() {
        // Configure Firebase when the app starts
        FirebaseApp.configure()

        // Has to be created after FirebaseApp.configure()
        authManager = AuthManager()
    }

    var body: some Scene {
        WindowGroup {
            if authManager.user != nil {

                // There is a logged in user, show the tabs
                MainTabView()
                    .environment(authManager)
            } else {

                // No logged in user, show the login screen
                LoginView()
                    .environment(authManager)
            }
        }
    }
}
