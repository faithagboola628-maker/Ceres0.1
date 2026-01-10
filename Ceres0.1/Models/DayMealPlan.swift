//
//  DayMealPlan.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 12/24/25.
//


import Foundation

struct DayMealPlan: Identifiable, Codable {
    let id: UUID
    var date: Date
    var breakfast: MealSlot?
    var lunch: MealSlot?
    var dinner: MealSlot?
    var snack: MealSlot?
    
    init(id: UUID = UUID(), date: Date, breakfast: MealSlot? = nil, lunch: MealSlot? = nil, dinner: MealSlot? = nil, snack: MealSlot? = nil) {
        self.id = id
        self.date = date
        self.breakfast = breakfast
        self.lunch = lunch
        self.dinner = dinner
        self.snack = snack
    }
    
    static func emptyWeek(startingFrom date: Date) -> [DayMealPlan] {
        (0..<7).map { offset in
            let dayDate = Calendar.current.date(byAdding: .day, value: offset, to: date) ?? date
            return DayMealPlan(date: dayDate)
        }
    }
    
    var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }
}
