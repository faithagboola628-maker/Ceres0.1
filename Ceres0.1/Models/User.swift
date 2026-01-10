//
//  User.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI

struct User: Identifiable, Codable {
    let id = UUID()
    var username: String
    var profileImage: String?
    var followers: Int = 0
    var following: Int = 0
    var isFollowed: Bool = false
}
//friends and profile data struct
