//
//  SignUpView.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import SwiftUI

struct SignUpView: View {

    @Environment(AuthManager.self) var authManager

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""

    private var passwordsMatch: Bool {
        !password.isEmpty && password == confirmPassword
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Create account")
                .font(.largeTitle)
                .bold()

            Group {
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .accessibilityIdentifier("signUpEmailField")
                SecureField("Password (6+ characters)", text: $password)
                    .accessibilityIdentifier("signUpPasswordField")
                SecureField("Confirm password", text: $confirmPassword)
                    .accessibilityIdentifier("signUpConfirmField")
            }
            .textFieldStyle(.roundedBorder)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()

            if !confirmPassword.isEmpty && !passwordsMatch {
                Text("The passwords don't match")
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            if let errorMessage = authManager.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            Button {
                authManager.signUp(email: email, password: password)
            } label: {
                Text("Create Account")
                    .bold()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .disabled(email.isEmpty || !passwordsMatch)
            .accessibilityIdentifier("createAccountButton")

            Spacer()
        }
        .padding(.horizontal, 32)
        .onAppear {
            authManager.errorMessage = nil
        }
    }
}

#Preview {
    NavigationStack {
        SignUpView()
            .environment(AuthManager(isMocked: true))
    }
}
