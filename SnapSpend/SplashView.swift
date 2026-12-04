//
//  SplashView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 12/3/26.
//

import SwiftUI

// Intro screen when the app opens, with my name and Z number
struct SplashView: View {

    @State private var appeared: Bool = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.2, green: 0.78, blue: 0.35), Color(red: 0, green: 0.48, blue: 0.55)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 14) {
                Image(systemName: "doc.text.viewfinder")
                    .font(.system(size: 80, weight: .semibold))
                    .foregroundStyle(.white)
                    .scaleEffect(appeared ? 1 : 0.7)

                Text("SnapSpend")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Snap the receipt, forget it.")
                    .foregroundStyle(.white.opacity(0.85))

                VStack(spacing: 4) {
                    Text("Rafael Eskinazi")
                        .font(.headline)
                    Text("Z23346103")
                        .font(.subheadline)
                }
                .foregroundStyle(.white)
                .padding(.top, 40)
                .accessibilityIdentifier("splashName")
            }
            .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                appeared = true
            }
        }
    }
}

#Preview {
    SplashView()
}
