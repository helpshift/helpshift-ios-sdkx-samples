//
//  OldLoginView.swift
//  Falcon
//
//  Created by Arif Ashraf on 23/06/26.
//  Copyright © 2026 Helpshift. All rights reserved.
//

import SwiftUI
import HelpshiftX

struct OldLoginView: View {
    var onLoginSuccess: (([String: String]) -> Void)?

    @State private var userName = ""
    @State private var userId = ""
    @State private var userEmail = ""
    @State private var enableIdentityVerification = false
    @State private var secretKey = ""
    @State private var generatedToken = ""

    var body: some View {
        ScrollView {
            LoginFormCard(
                userName: $userName,
                userId: $userId,
                userEmail: $userEmail,
                enableIdentityVerification: $enableIdentityVerification,
                secretKey: $secretKey,
                generatedToken: $generatedToken,
                onLogin: login,
                onClearAnon: clearAnon
            )
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Email & Uid Login")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func login() {
        var loginData = [
            HelpshiftUserIdentifier: userId,
            HelpshiftUserName: userName,
            HelpshiftUserEmail: userEmail
        ]
        if enableIdentityVerification && !generatedToken.isEmpty {
            loginData[HelpshiftUserAuthToken] = generatedToken
        }
        let filteredUser = loginData.filter { !$0.value.isEmpty }
        let loginSuccess = Helpshift.loginUser(filteredUser)
        if loginSuccess {
            AppData.saveCurrentUserInfo(filteredUser)
            AppData.saveIsLoggedIn(true)
            onLoginSuccess?(filteredUser)
        }
    }

    private func clearAnon() {
        Helpshift.clearAnonymousUser(onLogin: true)
        AppData.saveCurrentUserInfo([:])
        userName = ""
        userId = ""
        userEmail = ""
        enableIdentityVerification = false
        secretKey = ""
        generatedToken = ""
    }
}

private struct LoginFormCard: View {
    @Binding var userName: String
    @Binding var userId: String
    @Binding var userEmail: String
    @Binding var enableIdentityVerification: Bool
    @Binding var secretKey: String
    @Binding var generatedToken: String
    let onLogin: () -> Void
    let onClearAnon: () -> Void

    var body: some View {
        VStack(alignment: .leading) {
            TextField("User Name", text: $userName)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .padding(.vertical)

            TextField("User ID", text: $userId)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .padding(.vertical)

            TextField("Email Address", text: $userEmail)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .padding(.vertical)

            Toggle(isOn: $enableIdentityVerification.animation()) {
                Text("Enable Identity Verification")
            }.padding(.bottom)

            if enableIdentityVerification {
                IdentityVerificationSection(
                    userId: userId,
                    userEmail: userEmail,
                    secretKey: $secretKey,
                    generatedToken: $generatedToken
                )
            }

            HStack {
                Button(action: onLogin) {
                    Text("Login")
                        .frame(maxWidth: .infinity)
                }
                .adaptiveProminentButtonStyle()
                .tint(.indigo)

                Button(action: onClearAnon) {
                    Text("Clear Anon")
                        .frame(maxWidth: .infinity)
                }
                .adaptiveProminentButtonStyle()
                .tint(.indigo)
            }
        }
        .padding()
        .background(Color(.systemBackground),
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private struct IdentityVerificationSection: View {
    let userId: String
    let userEmail: String
    @Binding var secretKey: String
    @Binding var generatedToken: String
    @ScaledMetric private var spacing: CGFloat = 6

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            HStack {
                TextField("Secret Key", text: $secretKey)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                Button("Generate HMAC") {
                    generatedToken = MockUserAuthTokenServer.generateHMAC(userId, userEmail, secretKey)
                }
                .adaptiveProminentButtonStyle()
                .tint(.indigo)
            }

            Text("Secret key should be generated from backend in production.")
                .font(.caption)
                .foregroundStyle(.secondary)

            if !generatedToken.isEmpty {
                Text("Generated token is \(generatedToken)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
        }
    }
}

#Preview {
    NavigationView { OldLoginView() }
}
