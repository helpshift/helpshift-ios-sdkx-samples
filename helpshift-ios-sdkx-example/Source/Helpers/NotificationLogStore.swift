//
//  NotificationLogStore.swift
//  Falcon
//
//  Created by Arif Ashraf on 24/09/25.
//  Copyright © 2025 Helpshift. All rights reserved.
//

import Foundation

class NotificationLogStore: ObservableObject {
    static let shared = NotificationLogStore()

    @Published private(set) var logs: [NotificationLog] = []

    private init() {
        self.logs = AppData.pushPayloadInfo
    }

    func addNotification(from userInfo: [AnyHashable: Any], source: String) {
        let origin = userInfo["origin"] as? String ?? "unknown"
        let aps = userInfo["aps"] as? [String: Any]

        // Extract alert – handle both string and dictionary
        var alertText: String?
        if let alert = aps?["alert"] as? String {
            alertText = alert
        } else if let alertDict = aps?["alert"] as? [String: Any],
                  let jsonData = try? JSONSerialization.data(withJSONObject: alertDict, options: .prettyPrinted),
                  let jsonString = String(data: jsonData, encoding: .utf8) {
            alertText = jsonString
        } else {
            alertText = "No Alert"
        }

        // Extract proactive-specific data
        let type = userInfo["type"] as? String
        let proactiveId = userInfo["id"] as? String
        let analyticsId = userInfo["analyticsId"] as? String

        // Extract support-specific data
        let issueType = userInfo["issue_type"] as? String
        let issueId = userInfo["issue_id"] as? String
        let appName = (Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") ?? Bundle.main.object(forInfoDictionaryKey: "CFBundleName")) as? String ?? "Unknown App"

        // Convert entire userInfo to JSON string (for payload display)
        var payloadString: String?
        if let data = try? JSONSerialization.data(withJSONObject: userInfo, options: .prettyPrinted) {
            payloadString = String(data: data, encoding: .utf8)
        }

        let log = NotificationLog(
            origin: origin,
            alert: alertText,
            time: Date(),
            issueType: issueType,
            issueId: issueId,
            appName: appName,
            source: source,
            payload: payloadString,
            type: type,
            proactiveId: proactiveId,
            analyticsId: analyticsId
        )

        DispatchQueue.main.async {
            self.logs.insert(log, at: 0)
            AppData.savePushPayloadInfo(self.logs)
        }
    }

    func clearPushLogs() {
        logs.removeAll()
        AppData.clearPushPayloadInfo()
    }
}
