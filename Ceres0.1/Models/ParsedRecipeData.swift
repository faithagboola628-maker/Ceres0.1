//
//  ParsedRecipeData.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 10/14/25.
//

struct ParsedRecipeData {
        var name: String
        var ingredients: [String]
        var instructions: [String]
        var cookingTime: Int? = nil
        var servings: Int? = nil
        var nutrition: NutritionInfo? = nil
        var tags: [String] = []
    }
