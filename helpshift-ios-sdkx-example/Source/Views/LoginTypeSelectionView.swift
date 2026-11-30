//
//  LoginTypeSelectionView.swift
//  Falcon
//
//  Created by Arif Ashraf on 19/06/26.
//  Copyright © 2026 Helpshift. All rights reserved.
//

import SwiftUI

struct LoginTypeSelectionView: View {
    var onLoginSuccess: (() -> Void)?
    @State private var selectedType: LoginType = .userIdentity
    @State private var navigate = false

    var body: some View {
        List {
            Section {
                LoginTypeBanner()
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)

            Section("Choose login type") {
                Picker("Login type", selection: $selectedType) {
                    ForEach(LoginType.allCases) { type in
                        LoginTypeRow(type: type)
                            .tag(type)
                    }
                }
                .labelsHidden()
                .pickerStyle(.inline)
            }

            Section {
                ContinueButton { handleContinue() }
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        }
        .listStyle(.insetGrouped)
        .background(
            NavigationLink(isActive: $navigate) {
                destinationView
            } label: { EmptyView() }
                .hidden()
        )
    }

    private func handleContinue() {
        switch selectedType {
        case .anonymous:
            AppData.saveLoginType(.anonymous)
            AppData.saveIsLoggedIn(true)
            onLoginSuccess?()
        case .userIdentity, .emailUserId:
            navigate = true
        }
    }

    @ViewBuilder
    private var destinationView: some View {
        switch selectedType {
        case .anonymous:
            EmptyView()
        case .userIdentity:
            LoginFormView(loginType: .userIdentity, onLoginSuccess: onLoginSuccess) {
                IdentityLoginView(onLoginSuccess: $0)
            }
        case .emailUserId:
            LoginFormView(loginType: .emailUserId, onLoginSuccess: onLoginSuccess) {
                OldLoginView(onLoginSuccess: $0)
            }
        }
    }
}

private struct LoginFormView<Form: View>: View {
    let loginType: LoginType
    var onLoginSuccess: (() -> Void)?
    let form: (@escaping ([String: String]) -> Void) -> Form

    var body: some View {
        form { userInfo in
            AppData.saveCurrentUserInfo(userInfo)
            AppData.saveLoginType(loginType)
            onLoginSuccess?()
        }
    }
}

private struct LoginTypeBanner: View {
    @ScaledMetric private var iconSize: CGFloat = 64
    @ScaledMetric private var verticalPadding: CGFloat = 32

    var body: some View {
        VStack {
            iconView
                .frame(width: iconSize, height: iconSize)
                .clipShape(RoundedRectangle(cornerRadius: iconSize * 0.2, style: .continuous))

            Text("Helpshift Demo App")
                .font(.title2.bold())
                .foregroundStyle(Color(.systemBackground))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, verticalPadding)
        .background(Color.indigo)
    }

    @ViewBuilder
    private var iconView: some View {
        if let uiImage = UIApplication.shared.primaryAppIcon {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else {
            Color(.black)
                .overlay {
                    Text("H")
                        .font(.system(size: iconSize * 0.55, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(.systemCyan))
                }
        }
    }
}

private struct LoginTypeRow: View {
    let type: LoginType

    var body: some View {
        Label {
            Text(type.title)
            Text(type.subtitle)
        } icon: {
            LetterAvatar(letter: type.letter)
        }
    }
}

private struct LetterAvatar: View {
    let letter: String
    @ScaledMetric private var diameter: CGFloat = 36

    var body: some View {
        Circle()
            .fill(Color.indigo.opacity(0.15))
            .frame(width: diameter, height: diameter)
            .overlay {
                Text(letter)
                    .font(.headline)
                    .foregroundStyle(Color.indigo)
            }
    }
}

private struct ContinueButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Continue")
                .frame(maxWidth: .infinity)
        }
        .adaptiveProminentButtonStyle()
        .controlSize(.large)
        .tint(.indigo)
    }
}

#Preview {
    LoginTypeSelectionView()
}
