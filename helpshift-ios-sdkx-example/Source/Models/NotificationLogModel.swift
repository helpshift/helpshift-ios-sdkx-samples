//
//  NotificationLogModel.swift
//  Falcon
//
//  Created by Arif Ashraf on 24/09/25.
//  Copyright © 2025 Helpshift. All rights reserved.
//

import Foundation

struct NotificationLog: Identifiable, Codable {
    var id: UUID = UUID()
    let origin: String
    let alert: String?
    let time: Date
    let issueType: String?
    let issueId: String?
    let appName: String
    let source: String
    let payload: String?
    let type: String?
    let proactiveId: String?
    let analyticsId: String?
}
