//
//  UserIdentityInputMode.swift
//  Falcon
//
//  Created by Arif Ashraf on 22/06/26.
//  Copyright © 2026 Helpshift. All rights reserved.
//

import Foundation

enum UserIdentityInputMode: String, CaseIterable, Identifiable {
    case manual = "Enter Data Manually"
    case jwt = "Paste JWT Token"

    var id: String { rawValue }
}
