//
//  MealPlanViewModel.swift
//  Ceres0.1
//
//  View model for meal planning logic
//

import Foundation
import Combine

class MealPlanViewModel: ObservableObject {
    @Published var mealPlans: [MealPlan] = []
    @Published var currentMealPlan: MealPlan?
    @Published var currentWeekOffset: Int = 0
    
    private let userDefaultsKey = "mealPlans"
    
    // MARK: - Computed Properties
    
    var currentWeekTitle: String {
        guard let plan = currentMealPlan else { return "This Week" }
        
        let calendar = Calendar.current
        let today = Date().startOfWeek()
        let planWeek = plan.startDate
        
        if calendar.isDate(planWeek, equalTo: today, toGranularity: .weekOfYear) {
            return "This Week"
        } else if calendar.isDate(planWeek, equalTo: calendar.date(byAdding: .weekOfYear, value: 1, to: today)!, toGranularity: .weekOfYear) {
            return "Next Week"
        } else if calendar.isDate(planWeek, equalTo: calendar.date(byAdding: .weekOfYear, value: -1, to: today)!, toGranularity: .weekOfYear) {
            return "Last Week"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            return "\(formatter.string(from: planWeek)) - \(formatter.string(from: plan.endDate))"
        }
    }
    
    // MARK: - Load/Save
    
    func loadMealPlans() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decoded = try? JSONDecoder().decode([MealPlan].self, from: data) {
            mealPlans = decoded
        }
        loadCurrentWeek()
    }
    
    func loadCurrentWeek() {
        let targetWeek = Date().startOfWeek().addingTimeInterval(TimeInterval(currentWeekOffset * 7 * 24 * 60 * 60))
        let weekEnd = Calendar.current.date(byAdding: .day, value: 6, to: targetWeek) ?? targetWeek
        
        if let existingPlan = mealPlans.first(where: { Calendar.current.isDate($0.startDate, equalTo: targetWeek, toGranularity: .weekOfYear) }) {
            currentMealPlan = existingPlan
        } else {
            let newPlan = MealPlan(
                startDate: targetWeek,
                endDate: weekEnd
            )
            mealPlans.append(newPlan)
            currentMealPlan = newPlan
            saveMealPlans()
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
    
    private func saveMealPlans() {
        if let encoded = try? JSONEncoder().encode(mealPlans) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    // MARK: - Navigation
    
    func goToNextWeek() {
        currentWeekOffset += 1
        loadCurrentWeek()
    }
    
    func goToPreviousWeek() {
        currentWeekOffset -= 1
        loadCurrentWeek()
    }
    
    // MARK: - Meal Management
    
    func addMeal(date: Date, mealType: String, recipe: Recipe) {
        guard var plan = currentMealPlan else { return }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MMM d"
        let dayKey = dateFormatter.string(from: date)
        
        if plan.meals[dayKey] == nil {
            plan.meals[dayKey] = [:]
        }
        plan.meals[dayKey]?[mealType] = recipe
        
        updatePlan(plan)
    }
    
    func removeMeal(date: Date, mealType: String) {
        guard var plan = currentMealPlan else { return }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MMM d"
        let dayKey = dateFormatter.string(from: date)
        
        plan.meals[dayKey]?[mealType] = nil
        
        updatePlan(plan)
    }
    
    func clearCurrentWeek() {
        guard let plan = currentMealPlan else { return }
        
        if let index = mealPlans.firstIndex(where: { $0.id == plan.id }) {
            mealPlans[index] = MealPlan(
                startDate: plan.startDate,
                endDate: plan.endDate,
                meals: [:],
                isAIGenerated: plan.isAIGenerated
            )
            currentMealPlan = mealPlans[index]
            saveMealPlans()
        }
    }
    
    private func updatePlan(_ plan: MealPlan) {
        if let index = mealPlans.firstIndex(where: { $0.id == plan.id }) {
            mealPlans[index] = plan
        }
        currentMealPlan = plan
        saveMealPlans()
    }
    
    // MARK: - Batch Operations
    
    func getAllMealsForWeek() -> [Recipe] {
        guard let plan = currentMealPlan else { return [] }
        
        var recipes: [Recipe] = []
        for (_, dayMeals) in plan.meals {
            for (_, recipe) in dayMeals {
                if let recipe = recipe {
                    recipes.append(recipe)
                }
            }
        }
        return recipes
    }
    
    func getShoppingListFromMealPlan() -> [String] {
        let recipes = getAllMealsForWeek()
        var ingredients: [String] = []
        
        for recipe in recipes {
            ingredients.append(contentsOf: recipe.ingredients)
        }
        
        // Remove duplicates
        return Array(Set(ingredients)).sorted()
    }
}
