//
//  AuthManager.swift
//  SnapSpend
//
//  Created by Rafael Eskinazi on 11/25/26.
//

import Foundation
import FirebaseAuth

@Observable
class AuthManager {

    // The logged in user (User comes from FirebaseAuth)
    var user: User?

    // Message shown on the login and sign up screens when something fails
    var errorMessage: String?

    // true to use mocked data, for the previews
    let isMocked: Bool

    var userEmail: String? {
        isMocked ? "reskinazi2015@fau.edu" : user?.email
    }

    var userId: String? {
        isMocked ? "mockedUser" : user?.uid
    }

    private var handle: AuthStateDidChangeListenerHandle?

    init(isMocked: Bool = false) {
        self.isMocked = isMocked

        // Firebase caches the logged in user, the listener gives it back when the app starts
        if !isMocked {
            handle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
                self?.user = user
            }
        }
    }

    func signUp(email: String, password: String) {
        errorMessage = nil
        Task {
            do {
                let authResult = try await Auth.auth().createUser(withEmail: email, password: password)
                user = authResult.user
            } catch {
                print("Error signing up: \(error)")
                errorMessage = error.localizedDescription
            }
        }
    }

    func signIn(email: String, password: String) {
        errorMessage = nil
        Task {
            do {
                let authResult = try await Auth.auth().signIn(withEmail: email, password: password)
                user = authResult.user
            } catch {
                print("Error signing in: \(error)")
                errorMessage = error.localizedDescription
            }
        }
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
            user = nil
        } catch {
            print("Error signing out: \(error)")
        }
    }
}
