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

    // The intro screen shows for a moment when the app opens
    @State private var showSplash: Bool = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                if authManager.user != nil {

                    // There is a logged in user, show the tabs
                    MainTabView()
                        .environment(authManager)
                } else {

                    // No logged in user, show the login screen
                    LoginView()
                        .environment(authManager)
                }

                if showSplash {
                    SplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .task {
                try? await Task.sleep(for: .seconds(2))
                withAnimation(.easeInOut(duration: 0.4)) {
                    showSplash = false
                }
            }
        }
    }
}
