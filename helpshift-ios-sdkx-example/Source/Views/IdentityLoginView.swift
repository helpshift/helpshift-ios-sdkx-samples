//
//  UserIdentityLoginView.swift
//  Falcon
//
//  Copyright © 2024 Helpshift. All rights reserved.
//

import SwiftUI
import HelpshiftX

struct IdentityLoginView: View {
    var onLoginSuccess: (([String: String]) -> Void)?

    @State private var inputMode: UserIdentityInputMode = .manual

    // Manual mode state
    @State private var identifierValue = ""
    @State private var identityValue = ""
    @State private var selectedDate = Date()
    @State private var iatValue: Int?
    @State private var identities: [UserIdentity] = []
    @State private var newIdentity = UserIdentity()
    @State private var secretKey = ""
    @State private var metaKey = ""
    @State private var metaValue = ""

    // JWT mode state
    @State private var pastedToken = ""

    // Shared state
    @State private var loginDataKey = ""
    @State private var loginDataValue = ""
    @State private var loginData: [String: String] = [:]
    @State private var loginResponse = ""
    @State private var loginResponseColor = Color.primary

    var body: some View {
        VStack {
            InputModePicker(selected: $inputMode)
                .padding()

            ScrollView {
                VStack {
                    switch inputMode {
                    case .manual:
                        ManualInputSection(
                            identifierValue: $identifierValue,
                            identityValue: $identityValue,
                            selectedDate: $selectedDate,
                            iatValue: $iatValue,
                            identities: $identities,
                            newIdentity: $newIdentity,
                            secretKey: $secretKey,
                            metaKey: $metaKey,
                            metaValue: $metaValue
                        )
                    case .jwt:
                        JWTInputSection(pastedToken: $pastedToken)
                    }

                    LoginDataSection(
                        loginDataKey: $loginDataKey,
                        loginDataValue: $loginDataValue,
                        loginData: $loginData
                    )

                    if !loginResponse.isEmpty {
                        Text(loginResponse)
                            .foregroundStyle(loginResponseColor)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            LoginActionBar(
                onLogin: performLogin,
                onReset: resetAll,
                onAnonLogin: performAnonLogin
            )
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("UserHub Login")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { fetchStoredData() }
    }

    private func performLogin() {
        loginResponse = "In Progress..."
        loginResponseColor = .primary

        let identityJWT: String
        switch inputMode {
        case .manual:
            if identities.isEmpty {
                identityJWT = ""
            } else {
                guard !secretKey.isEmpty else {
                    loginResponse = "Error: Secret key not found"
                    loginResponseColor = .red
                    return
                }
                guard let jwt = Util.generateJWT(iat: iatValue, identities: identities, secretKey: secretKey) else {
                    loginResponse = "Error: Failed to generate JWT"
                    loginResponseColor = .red
                    return
                }
                identityJWT = jwt
            }
        case .jwt:
            let isValidJWT = pastedToken.split(separator: ".", omittingEmptySubsequences: false).count == 3
            if !pastedToken.isEmpty && !isValidJWT {
                loginResponse = "Error: Invalid JWT"
                loginResponseColor = .red
                return
            }
            identityJWT = pastedToken
        }

        Helpshift.login(withIdentity: identityJWT, config: loginData as [String: Any]) {
            loginResponse = "Login succeeded"
            loginResponseColor = .green
            storeData(token: identityJWT)
            AppData.saveIsLoggedIn(true)
            onLoginSuccess?([:])
        } failure: { reason, data in
            loginResponse = "Login failed: \(reason)\nData: \(data ?? [:])"
            loginResponseColor = .red
        }
    }

    private func performAnonLogin() {
        loginResponse = "In Progress..."
        loginResponseColor = .primary

        Helpshift.login(
            withIdentity: "",
            config: loginData as [String: Any]
        ) {
            loginResponse = "Anonymous login succeeded"
            loginResponseColor = .green
            AppData.saveIsLoggedIn(true)
            onLoginSuccess?([:])
        } failure: { reason, data in
            loginResponse = "Anonymous login failed: \(reason)\nData: \(data ?? [:])"
            loginResponseColor = .red
        }
    }

    private func resetAll() {
        identifierValue = ""
        identityValue = ""
        identities = []
        newIdentity = UserIdentity()
        iatValue = nil
        secretKey = ""
        metaKey = ""
        metaValue = ""
        pastedToken = ""
        loginDataKey = ""
        loginDataValue = ""
        loginData = [:]
        loginResponse = ""
    }

    private func fetchStoredData() {
        pastedToken = AppData.identityJwtToken
        secretKey = AppData.secretKey
    }

    private func storeData(token: String) {
        AppData.saveIdentityJWTToken(token)
        AppData.saveSecretKey(secretKey)
    }
}

private struct InputModePicker: View {
    @Binding var selected: UserIdentityInputMode

    var body: some View {
        Picker("Input", selection: $selected.animation()) {
            ForEach(UserIdentityInputMode.allCases) { mode in
                Text(mode.rawValue)
                    .font(.subheadline)
                    .tag(mode)
            }
        }
        .pickerStyle(.segmented)
    }
}

private struct ManualInputSection: View {
    @Binding var identifierValue: String
    @Binding var identityValue: String
    @Binding var selectedDate: Date
    @Binding var iatValue: Int?
    @Binding var identities: [UserIdentity]
    @Binding var newIdentity: UserIdentity
    @Binding var secretKey: String
    @Binding var metaKey: String
    @Binding var metaValue: String

    var body: some View {
        VStack {
            IdentityFieldsCard(
                identifierValue: $identifierValue,
                identityValue: $identityValue,
                selectedDate: $selectedDate,
                iatValue: $iatValue,
                identities: $identities,
                newIdentity: $newIdentity
            )
            MetaDataCard(metaKey: $metaKey, metaValue: $metaValue, newIdentity: $newIdentity)
            SecretKeyCard(secretKey: $secretKey)
        }
        .padding()
    }
}

struct IdentityFieldsCard: View {
    @Binding var identifierValue: String
    @Binding var identityValue: String
    @Binding var selectedDate: Date
    @Binding var iatValue: Int?
    @Binding var identities: [UserIdentity]
    @Binding var newIdentity: UserIdentity

    @State private var showDatePicker = false

    private var identitiesJSON: String {
        let identitiesArray = identities.map { identity -> [String: Any] in
            var identityDict: [String: Any] = [
                identity.identifierKey: identity.identifierValue
            ]
            if !identity.identityValue.isEmpty {
                identityDict[identity.valueKey] = identity.identityValue
            }
            if let metadata = identity.metadata {
                identityDict["metadata"] = metadata
            }
            return identityDict
        }
        let iat = iatValue ?? Int(Date().timeIntervalSince1970)
        let jsonDict: [String: Any] = ["identities": identitiesArray, "iat": iat]
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: jsonDict, options: .prettyPrinted)
            return String(data: jsonData, encoding: .utf8) ?? "Error converting JSON data to string"
        } catch {
            return "Error generating JSON: \(error)"
        }
    }

    var body: some View {
        FormCard(title: "IDENTITY FIELDS") {
            LabeledTextField(label: "Identifier", placeholder: "eg: uid, email, ...", text: $identifierValue)
            LabeledTextField(label: "Value", placeholder: "eg: 1, user@example.com, ...", text: $identityValue)
            IATRow(
                selectedDate: $selectedDate,
                showDatePicker: $showDatePicker,
                onAddIdentity: addIdentity
            )
            Text(identitiesJSON)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
        }
        .sheet(isPresented: $showDatePicker) {
            IATDatePickerSheet(selectedDate: $selectedDate, iatValue: $iatValue)
        }
    }

    private func addIdentity() {
        identities.append(UserIdentity(
            identifierKey: "identifier",
            identifierValue: identifierValue,
            valueKey: "value",
            identityValue: identityValue,
            metadata: newIdentity.metadata
        ))
        identifierValue = ""
        identityValue = ""
        newIdentity.metadata = nil
    }
}

private struct IATRow: View {
    @Binding var selectedDate: Date
    @Binding var showDatePicker: Bool
    let onAddIdentity: () -> Void

    var body: some View {
        HStack {
            Text("IAT").foregroundStyle(.secondary)
            Text(Util.format(selectedDate)).font(.subheadline)
            Spacer()
            Button("Change") { showDatePicker = true }
                .adaptiveProminentButtonStyle()
                .tint(.indigo)
                .controlSize(.small)
            Button("Add Identity", action: onAddIdentity)
                .adaptiveProminentButtonStyle()
                .tint(.indigo)
                .controlSize(.small)
        }
    }
}

private struct IATDatePickerSheet: View {
    @Binding var selectedDate: Date
    @Binding var iatValue: Int?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            DatePicker(
                "Select IAT Date",
                selection: $selectedDate,
            )
            .datePickerStyle(.graphical)
            .tint(.indigo)
            .padding()
            .navigationTitle("IAT Date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        iatValue = Int(selectedDate.timeIntervalSince1970)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct SecretKeyCard: View {
    @Binding var secretKey: String

    var body: some View {
        FormCard(title: "Secret Key") {
            TextField("Enter Secret key from dashboard", text: $secretKey)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
    }
}

private struct MetaDataCard: View {
    @Binding var metaKey: String
    @Binding var metaValue: String
    @Binding var newIdentity: UserIdentity

    var body: some View {
        FormCard(title: "Meta Data") {
            KeyValueAddRow(key: $metaKey, value: $metaValue, onAdd: addMetadata)
            Text(Util.prettyPrintedJSON(from: newIdentity.metadata ?? [:]))
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
        }
    }

    private func addMetadata() {
        if newIdentity.metadata == nil { newIdentity.metadata = [:] }
        newIdentity.metadata?[metaKey] = metaValue
        metaKey = ""
        metaValue = ""
    }
}

private struct JWTInputSection: View {
    @Binding var pastedToken: String
    @ScaledMetric private var minHeight: CGFloat = 100

    var body: some View {
        FormCard(title: "Enter JWT Token") {
            TextEditor(text: $pastedToken)
                .frame(minHeight: minHeight)
                .font(.system(.body, design: .monospaced))
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(Color(.systemGray4), lineWidth: 1)
                )
        }
    }
}

private struct LoginDataSection: View {
    @Binding var loginDataKey: String
    @Binding var loginDataValue: String
    @Binding var loginData: [String: String]

    var body: some View {
        FormCard(title: "Login Data") {
            KeyValueAddRow(key: $loginDataKey, value: $loginDataValue, onAdd: addLoginData)
            Text(loginData.isEmpty ? "{}" : Util.prettyPrintedJSON(from: loginData))
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
        }
    }

    private func addLoginData() {
        guard !loginDataKey.isEmpty else { return }
        loginData[loginDataKey] = loginDataValue
        loginDataKey = ""
        loginDataValue = ""
    }
}

private struct LoginActionBar: View {
    let onLogin: () -> Void
    let onReset: () -> Void
    let onAnonLogin: () -> Void

    var body: some View {
        HStack {
            Button("Login", action: onLogin)
            Button("Reset Config", action: onReset)
            Button("Anon Login", action: onAnonLogin)
        }
        .frame(maxWidth: .infinity)
        .adaptiveProminentButtonStyle()
        .tint(.indigo)
        .padding()
        .background(.ultraThinMaterial)
    }
}

private struct FormCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }
}

private struct LabeledTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    @ScaledMetric private var labelWidth: CGFloat = 80

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
                .frame(width: labelWidth, alignment: .leading)
            TextField(placeholder, text: $text)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
    }
}

private struct KeyValueAddRow: View {
    @Binding var key: String
    @Binding var value: String
    let onAdd: () -> Void

    var body: some View {
        HStack {
            TextField("Key", text: $key)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            TextField("Value", text: $value)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            Button("Add", action: onAdd)
                .adaptiveProminentButtonStyle()
                .tint(.indigo)
        }
    }
}

#Preview {
    NavigationView { IdentityLoginView() }
}
