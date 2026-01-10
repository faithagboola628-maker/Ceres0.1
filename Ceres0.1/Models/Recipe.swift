//
//  Recipe.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//
import Foundation

struct Recipe: Identifiable, Codable {
    var id = UUID()
    var name: String
    var ingredients: [String]
    var instructions: [String]
    var cookingTime: Int
    var servings: Int
    var difficulty: Difficulty
    var tags: [String]
    var nutrition: NutritionInfo
    var imageURL: String?
    var isLiked: Bool = false
    var isSaved: Bool = false
    var author: User?
    var createdAt: Date = Date()
    
    enum Difficulty: String, CaseIterable, Codable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
    }
}



//recipe data struct
