//
//  MainTabView.swift
//  Falcon
//
//  Created by Arif Ashraf on 23/06/26.
//  Copyright © 2026 Helpshift. All rights reserved.
//

import SwiftUI
import HelpshiftX

struct MainTabView: View {
    var onLogout: () -> Void
    @State private var selectedTab: AppTab = .home
    @State private var config: [String: Any] = ConfigScreen.defaultConfig

    private var appName: String {
        Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String
        ?? Bundle.main.infoDictionary?["CFBundleName"] as? String
        ?? "Falcon"
    }

    private var visibleTabs: [AppTab] {
        AppTab.allCases.filter { tab in
            tab != .user || AppData.isIdentityLoginUser
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(visibleTabs, id: \.self) { tab in
                NavigationView {
                    tabDestination(for: tab)
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button {
                                    Helpshift.logout()
                                    onLogout()
                                } label: {
                                    Label("Logout", systemImage: "rectangle.portrait.and.arrow.right")
                                }
                            }
                        }
                }
                .navigationViewStyle(.stack)
                .tabItem {
                    Label(tab.rawValue, systemImage: tab.systemImage)
                }
                .tag(tab)
            }
        }
        .tint(.indigo)
        .navigationTitle(appName)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
    }

    //TODO: Replace with respective UI Screens
    @ViewBuilder
    private func tabDestination(for tab: AppTab) -> some View {
        switch tab {
        case .home:   HomeScreen(config: config)
        case .user:   UserScreen()
        case .config: ConfigScreen(config: $config)
        case .notif:  NotificationScreen()
        }
    }
}

#Preview {
    NavigationView {
        MainTabView() {}
    }
}
