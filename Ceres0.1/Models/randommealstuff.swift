//
//  randommealstuff.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 12/24/25.
//
import Foundation
struct MealSlot: Identifiable, Codable {
    let id: UUID
    var recipeName: String
    var recipeId: UUID?
    var author: String
    var cookingTime: Int // minutes
    var imageURL: String?
    var servings: Int
    
    init(id: UUID = UUID(), recipeName: String, recipeId: UUID? = nil, author: String = "Ceres AI", cookingTime: Int, imageURL: String? = nil, servings: Int = 2) {
        self.id = id
        self.recipeName = recipeName
        self.recipeId = recipeId
        self.author = author
        self.cookingTime = cookingTime
        self.imageURL = imageURL
        self.servings = servings
    }
}

// MARK: - Meal Type Enum

enum MealType: String, CaseIterable, Codable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snack = "Snack"
}

// MARK: - Date Extension

extension Date {
    func startOfWeek() -> Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        return calendar.date(from: components) ?? self
    }
}
