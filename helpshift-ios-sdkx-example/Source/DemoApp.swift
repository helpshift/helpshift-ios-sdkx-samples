//
//  DemoApp.swift
//  Copyright © 2023 Helpshift. All rights reserved.
//

import SwiftUI
import HelpshiftX

typealias AppData = DemoAppData

@main
struct DemoApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

struct RootView: View {
    @State private var isLoggedIn = AppData.isLoggedIn

    var body: some View {
        innerBody
            .id(isLoggedIn)
            .onOpenURL { url in
                DeepLinkHandler.handle(url)
            }
    }

    @ViewBuilder private var innerBody: some View {
        if isLoggedIn {
            MainTabView(onLogout: {
                AppData.saveIsLoggedIn(false)
                AppData.saveCurrentUserInfo([:])
                AppData.saveLoginType(.anonymous)
                isLoggedIn = false
            })
        } else {
            NavigationView {
                LoginTypeSelectionView(onLoginSuccess: { isLoggedIn = true })

            }
            .navigationViewStyle(.stack)
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {

    // Dependencies
    let helpshiftConfig = HelpshiftProactiveConfig()
    let helpshiftDelegates = HelpshiftDelegates()
    let notificationHandler = NotificationHandler()

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        Helpshift.install(withPlatformId: AppData.platformId,
                          domain: AppData.domain,
                          config: ["enableLogging": true]) // Should be `false` in production
        Helpshift.sharedInstance().delegate = helpshiftDelegates
        Helpshift.sharedInstance().proactiveAPIConfigCollectorDelegate = helpshiftConfig
        AppData.applyToSdk()
        notificationHandler.registerForPush()
        return true
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        notificationHandler.handleRegister(deviceToken: deviceToken)
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        notificationHandler.handleRegisterFail(error: error)
    }

    func application(
        _ application: UIApplication,
        didReceiveRemoteNotification userInfo: [AnyHashable : Any]
    ) async -> UIBackgroundFetchResult {
        return await notificationHandler.handleRemoteNotification(userInfo)
    }
}
