//
//  ContentView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI

struct ContentView: View {

    @Environment(AuthManager.self) var authManager

    var body: some View {
        VStack(spacing: 12) {
            Text("Logged in as \(authManager.userEmail ?? "")")
            Button("Log Out") {
                authManager.signOut()
            }
        }
        .padding()
    }
}

#Preview {
    ContentView()
        .environment(AuthManager(isMocked: true))
}
