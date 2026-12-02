//
//  AppTab.swift
//  Falcon
//
//  Created by Arif Ashraf on 23/06/26.
//  Copyright © 2026 Helpshift. All rights reserved.
//

import Foundation

enum AppTab: String, CaseIterable {
    case home = "Home"
    case user = "User"
    case config = "Config"
    case notif = "Notif"

    var systemImage: String {
        switch self {
        case .home: return "house.fill"
        case .user: return "person"
        case .config: return "ticket.fill"
        case .notif: return "bell"
        }
    }
}
