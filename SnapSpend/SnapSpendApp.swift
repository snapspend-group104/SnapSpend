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

    init() {
        // Configure Firebase when the app starts
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
