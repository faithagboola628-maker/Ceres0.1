//
//  MealPlan.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI
import Foundation

struct MealPlan: Identifiable, Codable {
    let id: UUID
    var startDate: Date
    var endDate: Date
    var meals: [String: [String: Recipe?]] // [DayName: [MealType: Recipe?]]
    var isAIGenerated: Bool
    
    init(
        id: UUID = UUID(),
        startDate: Date,
        endDate: Date,
        meals: [String: [String: Recipe?]] = [:],
        isAIGenerated: Bool = false
    ) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.meals = meals
        self.isAIGenerated = isAIGenerated
    }
}

extension Calendar {
    func firstDayOfMonth(for date: Date) -> Date {
        let components = self.dateComponents([.year, .month], from: date)
        return self.date(from: components) ?? date
    }
}
