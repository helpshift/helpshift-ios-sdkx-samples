//
//  LoginTypeModel.swift
//  Falcon
//
//  Created by Arif Ashraf on 19/06/26.
//  Copyright © 2026 Helpshift. All rights reserved.
//

import Foundation

enum LoginType: String, CaseIterable, Identifiable {
    case userIdentity
    case emailUserId
    case anonymous

    var id: String { title }

    var letter: String {
        switch self {
        case .userIdentity: return "U"
        case .emailUserId: return "E"
        case .anonymous: return "A"
        }
    }
    
    var title: String {
        switch self {
        case .userIdentity: return "User Identity"
        case .emailUserId: return "Email & User ID"
        case .anonymous: return "Anonymous User"
        }
    }

    var subtitle: String {
        switch self {
        case .userIdentity: return "JWT-based login with identifier and metadata"
        case .emailUserId: return "Login using email, name and user ID"
        case .anonymous: return "Continue without credentials"
        }
    }
}
