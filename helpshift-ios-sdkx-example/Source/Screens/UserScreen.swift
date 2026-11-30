//
//  UserScreen.swift
//  Falcon
//
//  Copyright © 2026 Helpshift. All rights reserved.
//

import SwiftUI
import HelpshiftX

struct UserScreen: View {
    @State private var masterManager = AttributesManager()
    @State private var appManager = AttributesManager()

    private let masterAttributeKeys = [
        "first_name", "last_name", "full_name", "display_name",
        "last_country", "last_city", "age", "lifetime_value",
        "user_persona", "user_vip_segment", "user_support_status",
        "last_active_date", "accepted_t_and_c", "preferred_language",
        "full_privacy_enabled", "new_tags", "tags_to_remove", "reset_tags"
    ]
    private let appAttributeKeys = [
        "device_model", "os_version", "app_version", "user_vip_segment",
        "sdk_version", "language", "app_rating", "user_paying_segment",
        "country", "user_support_status", "user_persona", "accepted_t_and_c",
        "user_level", "app_status", "city", "lifetime_value", "last_90d_spend",
        "count_transactions_90d", "count_transactions_lifetime",
        "count_refunds_90d", "iap_views_since_last_purchase",
        "last_purchase_date", "last_login_date"
    ]

    var body: some View {
        List {
            AddUserIdentityView()

            AttributeSection(
                title: "Master Attribute",
                buttonTitle: "Update Master Attributes",
                predefinedKeys: masterAttributeKeys,
                manager: $masterManager,
                type: .master
            )
            AttributeSection(
                title: "App Attribute",
                buttonTitle: "Update App Attributes",
                predefinedKeys: appAttributeKeys,
                manager: $appManager,
                type: .app
            )
        }
        .navigationTitle("User")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct AddUserIdentityView: View {
    @State private var identifierValue = ""
    @State private var identityValue = ""
    @State private var selectedDate = Date()
    @State private var iatValue: Int?
    @State private var identities: [UserIdentity] = []
    @State private var newIdentity = UserIdentity()
    @State private var secretKey = AppData.secretKey

    var body: some View {
        Section("Add another identity to the currently logged-in UserHub identity user.") {
            IdentityFieldsCard(
                identifierValue: $identifierValue,
                identityValue: $identityValue,
                selectedDate: $selectedDate,
                iatValue: $iatValue,
                identities: $identities,
                newIdentity: $newIdentity
            )
            SecretKeyCard(secretKey: $secretKey)

            Button("Add Identity", action: addIdentity)
                .frame(maxWidth: .infinity)
                .adaptiveProminentButtonStyle()
                .tint(.indigo)
        }
    }

    private func addIdentity() {
        guard !identities.isEmpty, !secretKey.isEmpty else { return }
        guard let token = Util.generateJWT(
            iat: iatValue,
            identities: identities,
            secretKey: secretKey
        ) else { return }

        Helpshift.addUserIdentities(token)
        AppData.saveSecretKey(secretKey)
    }
}

private struct AttributeSection: View {
    let title: String
    let buttonTitle: String
    let predefinedKeys: [String]
    @Binding var manager: AttributesManager
    let type: AttributeType

    var body: some View {
        Section(title) {
            PredefinedAttributeCard(predefinedKeys: predefinedKeys, manager: $manager)
            CustomUserFieldsCard(manager: $manager)
            PreviewCard(json: manager.attributesJSON)
            Button(buttonTitle) {
                manager.updateAttributes(type: type)
            }
            .frame(maxWidth: .infinity)
            .adaptiveProminentButtonStyle()
            .tint(.indigo)
        }
    }
}

private struct PredefinedAttributeCard: View {
    let predefinedKeys: [String]
    @Binding var manager: AttributesManager

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Menu {
                    ForEach(predefinedKeys, id: \.self) { key in
                        Button(key) {
                            manager.attributeKey = key
                        }
                    }
                } label: {
                    HStack {
                        Text("Predefined attribute")
                        Image(systemName: "chevron.down")
                            .font(.caption)
                    }
                }
                Spacer()
            }
            HStack {
                TextField("Attribute", text: $manager.attributeKey)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                TextField("Value", text: $manager.attributeValue)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                Button("Add") { manager.addAttribute() }
                    .adaptiveProminentButtonStyle()
                    .tint(.indigo)
            }
        }
    }
}

private struct CustomUserFieldsCard: View {
    @Binding var manager: AttributesManager

    var body: some View {
        VStack(alignment: .leading) {
            Label {
                VStack(alignment: .leading) {
                    Text("Custom User Fields")
                        .font(.subheadline.weight(.semibold))
                    Text("Add custom key-value pairs in Master attributes")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "pencil")
                    .foregroundStyle(.indigo)
            }
            HStack {
                TextField("Key", text: $manager.cufKey)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                TextField("Value", text: $manager.cufValue)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                Button("Add") { manager.addCuf() }
                    .adaptiveProminentButtonStyle()
                    .tint(.indigo)
            }
        }
    }
}

private struct PreviewCard: View {
    let json: String

    var body: some View {
        VStack(alignment: .leading) {
            Label {
                VStack(alignment: .leading) {
                    Text("Preview")
                        .font(.subheadline.weight(.semibold))
                    Text("Preview of update request")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "chevron.left.forwardslash.chevron.right")
                    .foregroundStyle(.indigo)
            }
            Text(json)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    NavigationView { UserScreen() }
}
