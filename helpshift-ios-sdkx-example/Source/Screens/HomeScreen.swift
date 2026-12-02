//
//  HomeScreen.swift
//  Falcon
//
//  Created by Arif Ashraf on 23/06/26.
//  Copyright © 2026 Helpshift. All rights reserved.
//

import SwiftUI
import HelpshiftX

struct HomeScreen: View {
    let config: [String: Any]

    var body: some View {
        List {
            chatSection
            FaqsSection(config: config)
            LanguageSection()
            BreadcrumbSection()
            NotificationSection()
            pushTokenSection
        }
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder private var chatSection: some View {
        Section {
            HStack {
                Button {
                    Helpshift.showConversation(withConfig: config)
                } label: {
                    Text("Chat")
                        .frame(maxWidth: .infinity)
                }

                Button {
                    Helpshift.showFAQs(withConfig: config)
                } label: {
                    Text("Helpcenter")
                        .frame(maxWidth: .infinity)
                }
            }
            .adaptiveProminentButtonStyle()
            .tint(.indigo)
        }
    }

    @ViewBuilder private var pushTokenSection: some View {
        let token = AppData.pushToken
        Section {
            Text(token.isBlank ? "<empty>" : token)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity)
        } header: {
            HStack {
                Label("Push Token", systemImage: "cube.transparent")
                Spacer()
                Button {
                    UIPasteboard.general.string = AppData.pushToken
                } label: {
                    Image(systemName: "doc.on.doc")
                }
                .disabled(token.isBlank)
            }
        }
    }
}

fileprivate struct FaqsSection: View {
    let config: [String: Any]
    @State private var sectionId = ""
    @State private var faqId = ""

    var body: some View {
        Section {
            faqRow(title: "Section ID", buttonTitle: "Show FAQ Section", id: $sectionId) {
                Helpshift.showFAQSection(sectionId, withConfig: config)
            }
            faqRow(title: "FAQ ID", buttonTitle: "Show Single FAQ", id: $faqId) {
                Helpshift.showSingleFAQ(faqId, withConfig: config)
            }
        } header: {
            Label("FAQs", systemImage: "questionmark.circle")
        }
    }

    @ViewBuilder private func faqRow(
        title: String,
        buttonTitle: String,
        id: Binding<String>,
        action: @escaping () -> Void
    ) -> some View {
        HStack {
            TextField(title, text: id)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
            Button(buttonTitle) {
                action()
            }
            .adaptiveProminentButtonStyle()
            .tint(.indigo)
        }
    }
}

fileprivate struct LanguageSection: View {
    @State private var languageStr = ""
    @State private var language: Language = Language(rawValue: AppData.language) ?? .custom

    var body: some View {
        Section {
            HStack {
                TextField("", text: $languageStr)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .disabled(disableLanguageTextField)
                Picker("", selection: $language) {
                    ForEach(Language.allCases, id: \.self) { language in
                        Text(language.title).lineLimit(1)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
            }
            HStack {
                Button {
                    AppData.saveLanguage(languageStr)
                    Helpshift.setLanguage(languageStr)
                } label: {
                    Text("Set language")
                        .frame(maxWidth: .infinity)
                }
                .tint(.indigo)

                Button {
                    AppData.saveLanguage("")
                    Helpshift.setLanguage(nil)
                    language = .custom
                    languageStr = ""
                } label: {
                    Text("Reset")
                        .frame(maxWidth: .infinity)
                }.tint(.red)
            }
            .adaptiveProminentButtonStyle()
        } header: {
            Label("SDK Language", systemImage: "globe")
        }
        .onChange(of: language) { newValue in
            if case .custom = language {
                // Do nothing
            } else {
                languageStr = newValue.rawValue
            }
        }
    }

    private var disableLanguageTextField: Bool {
        if case .custom = language {
            return false
        }
        return true
    }
}

fileprivate struct BreadcrumbSection: View {
    @State private var log = ""
    @State private var crumb = ""

    var body: some View {
        Section {
            inputRow(title: "Debug log", buttonTitle: "Add log", binding: $log) {
                Helpshift.addLog(log)
            }
            inputRow(title: "Breadcrumb", buttonTitle: "Leave crumb", binding: $crumb) {
                Helpshift.leaveBreadcrumb(crumb)
            }
            Button("Clear all breadcrumbs") {
                Helpshift.clearBreadcrumbs()
            }
            .tint(.red)
            .adaptiveProminentButtonStyle()
        } header: {
            Label("Breadcrumbs & Logs", systemImage: "bookmark")
        }
    }

    @ViewBuilder private func inputRow(
        title: String,
        buttonTitle: String,
        binding: Binding<String>,
        action: @escaping () -> Void
    ) -> some View {
        HStack {
            TextField(title, text: binding)
                .textFieldStyle(.roundedBorder)
            Button(buttonTitle) {
                action()
            }
            .adaptiveProminentButtonStyle()
            .tint(.indigo)
        }
    }
}

fileprivate struct NotificationSection: View {
    @State private var pauseInApp = false
    @State private var fetchFromServer = false

    var body: some View {
        Section {
            Toggle("Pause In-App Notifications", isOn: $pauseInApp)
            HStack {
                Button {
                    Helpshift.requestUnreadMessageCount(fetchFromServer)
                } label: {
                    Text("Fetch unread message count")
                        .frame(maxWidth: .infinity)
                }
                .adaptiveProminentButtonStyle()
                .tint(.indigo)
                VStack {
                    Text("From server?")
                    Toggle("From server?", isOn: $fetchFromServer)
                        .labelsHidden()
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
        } header: {
            Label("Notification APIs", systemImage: "bell")
        }
        .onChange(of: pauseInApp) { value in
            Helpshift.pauseDisplayOf(inAppNotification: value)
        }
    }
}

#Preview {
    NavigationView { HomeScreen(config: ConfigScreen.defaultConfig) }
}
