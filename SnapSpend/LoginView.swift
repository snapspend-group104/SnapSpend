//
//  LoginView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI

struct LoginView: View {

    @Environment(AuthManager.self) var authManager

    @State private var email: String = ""
    @State private var password: String = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Spacer()

                Image(systemName: "doc.text.viewfinder")
                    .font(.system(size: 60))
                    .foregroundStyle(.tint)
                Text("SnapSpend")
                    .font(.largeTitle)
                    .bold()
                Text("Snap the receipt, forget it.")
                    .foregroundStyle(.secondary)

                VStack {
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textContentType(.username)
                        .accessibilityIdentifier("emailField")
                    SecureField("Password", text: $password)
                        .textContentType(.password)
                        .accessibilityIdentifier("passwordField")
                }
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(.horizontal, 32)
                .padding(.top, 20)

                if let errorMessage = authManager.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .padding(.horizontal, 32)
                }

                Button {
                    authManager.signIn(email: email, password: password)
                } label: {
                    Text("Log In")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal, 32)
                .disabled(email.isEmpty || password.isEmpty)
                .accessibilityIdentifier("loginButton")

                NavigationLink("Don't have an account? Sign up") {
                    SignUpView()
                }
                .font(.footnote)
                .accessibilityIdentifier("signUpLink")

                Spacer()

                Text("Rafael Eskinazi - Z23346103")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom)
        }
    }
}

#Preview {
    LoginView()
        .environment(AuthManager(isMocked: true))
}
