//
//  access.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 10/21/25.
//

import Foundation

func getAPIKey() -> String {
    guard let filePath = Bundle.main.path(forResource: "secrets", ofType: "plist") else {
        fatalError("secrets.plist not found")
    }
    guard let plist = NSDictionary(contentsOfFile: filePath) else {
        fatalError("Could not load plist from file")
    }
    guard let apiKey = plist.object(forKey: "API_GEMINI") as? String else {
        fatalError("API key not found")
    }
    return apiKey
}
