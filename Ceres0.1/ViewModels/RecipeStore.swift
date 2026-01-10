//
//  RecipeStore.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import Foundation
import SwiftUI
import FirebaseStorage
import Observation

@Observable
class RecipeStore {
     var recipes: [Recipe] = []
     var savedRecipes: [Recipe] = []
     var groceryItems: [GroceryItem] = []
     var inventoryItems: [InventoryItem] = []
     var users: [User] = []
     var mealPlans: [MealPlan] = []

    
    private let recipesKey = "saved_recipes"
    private let groceryItemsKey = "saved_grocery_items"
    private let inventoryItemsKey = "saved_inventory_items"
    private let mealPlansKey = "saved_meal_plans"

    
    init() {
        loadRecipes()
        loadGroceryItems()
        loadInventoryItems()
        loadMealPlans()
        
        if recipes.isEmpty {
            loadSampleData()
        }
    }
    
    // MARK: - Persistence
    
    private func loadRecipes() {
        guard let data = UserDefaults.standard.data(forKey: recipesKey),
              let decoded = try? JSONDecoder().decode([Recipe].self, from: data) else {
            return
        }
        recipes = decoded
    }
    
    private func saveRecipes() {
        guard let encoded = try? JSONEncoder().encode(recipes) else {
            print("Failed to encode recipes")
            return
        }
        UserDefaults.standard.set(encoded, forKey: recipesKey)
    }
    private func loadMealPlans() {
        guard let data = UserDefaults.standard.data(forKey: mealPlansKey),
              let decoded = try? JSONDecoder().decode([MealPlan].self, from: data) else {
            return
        }
        mealPlans = decoded
    }

    private func saveMealPlans() {
        guard let encoded = try? JSONEncoder().encode(mealPlans) else {
            print("Failed to encode meal plans")
            return
        }
        UserDefaults.standard.set(encoded, forKey: mealPlansKey)
    }

    
    private func loadGroceryItems() {
        guard let data = UserDefaults.standard.data(forKey: groceryItemsKey),
              let decoded = try? JSONDecoder().decode([GroceryItem].self, from: data) else {
            return
        }
        groceryItems = decoded
    }
    
    private func saveGroceryItems() {
        guard let encoded = try? JSONEncoder().encode(groceryItems) else {
            print("Failed to encode grocery items")
            return
        }
        UserDefaults.standard.set(encoded, forKey: groceryItemsKey)
    }
    
    private func loadInventoryItems() {
        guard let data = UserDefaults.standard.data(forKey: inventoryItemsKey),
              let decoded = try? JSONDecoder().decode([InventoryItem].self, from: data) else {
            return
        }
        inventoryItems = decoded
    }
    
    private func saveInventoryItems() {
        guard let encoded = try? JSONEncoder().encode(inventoryItems) else {
            print("Failed to encode inventory items")
            return
        }
        UserDefaults.standard.set(encoded, forKey: inventoryItemsKey)
    }
    
    func saveMealPlanList() {
        saveMealPlans()
    }

    
    // MARK: - Recipe Management
    
    func addRecipe(_ recipe: Recipe) {
        recipes.insert(recipe, at: 0) // Add to beginning
        saveRecipes()
    }
    
    func updateRecipe(_ recipe: Recipe) {
        if let index = recipes.firstIndex(where: { $0.id == recipe.id }) {
            recipes[index] = recipe
            saveRecipes()
        }
    }
    
    func deleteRecipe(_ recipe: Recipe) {
        recipes.removeAll { $0.id == recipe.id }
        saveRecipes()
    }
    
    func toggleLike(_ recipe: Recipe) {
        if let index = recipes.firstIndex(where: { $0.id == recipe.id }) {
            recipes[index].isLiked.toggle()
            saveRecipes()
        }
    }
    
    func toggleSave(_ recipe: Recipe) {
        if let index = recipes.firstIndex(where: { $0.id == recipe.id }) {
            recipes[index].isSaved.toggle()
            
            if recipes[index].isSaved {
                if !savedRecipes.contains(where: { $0.id == recipe.id }) {
                    savedRecipes.append(recipes[index])
                }
            } else {
                savedRecipes.removeAll { $0.id == recipe.id }
            }
            
            saveRecipes()
        }
    }
    
    // MARK: - Public Save Methods
    
    func saveGroceryList() {
        saveGroceryItems()
    }
    
    func saveInventory() {
        saveInventoryItems()
    }
    // MARK: - Meal Plan Management

    func generateAIMealPlan(days: Int, restrictions: [DietaryRestriction]) -> MealPlan {
        let calendar = Calendar.current
        let startDate = calendar.startOfDay(for: Date())
        let endDate = calendar.date(byAdding: .day, value: days - 1, to: startDate) ?? startDate
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MMM d"
        
        var filteredRecipes = recipes
        
        // Filter recipes based on dietary restrictions
        if !restrictions.isEmpty {
            filteredRecipes = filteredRecipes.filter { recipe in
                restrictions.allSatisfy { restriction in
                    recipe.tags.contains(restriction.rawValue)
                }
            }
        }
        
        // If no recipes match restrictions, use all recipes
        if filteredRecipes.isEmpty {
            filteredRecipes = recipes
        }
        
        var mealsDict: [String: [String: Recipe?]] = [:]
        var currentDate = startDate
        
        for _ in 0..<days {
            let dayKey = dateFormatter.string(from: currentDate)
            
            // Randomly assign recipes for each meal
            let breakfast = filteredRecipes.randomElement()
            let lunch = filteredRecipes.randomElement()
            let dinner = filteredRecipes.randomElement()
            
            mealsDict[dayKey] = [
                "breakfast": breakfast,
                "lunch": lunch,
                "dinner": dinner
            ]
            
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        let planName = "AI Plan - \(dateFormatter.string(from: startDate))"
        
        return MealPlan(
            startDate: startDate,
            endDate: endDate,
            meals: mealsDict,
            isAIGenerated: true
        )
    }
    
    // MARK: - Sample Data
    
    private func loadSampleData() {
        // Sample recipes
        recipes = [
            Recipe(
                name: "Spaghetti Carbonara",
                ingredients: ["400g spaghetti", "200g pancetta", "4 eggs", "100g parmesan", "Black pepper"],
                instructions: ["Boil pasta", "Cook pancetta", "Mix eggs and cheese", "Combine all"],
                cookingTime: 25,
                servings: 4,
                difficulty: .medium,
                tags: ["Italian", "Quick", "Comfort Food"],
                nutrition: NutritionInfo(calories: 520, protein: 24.0, carbs: 45.0, fat: 28.0, fiber: 2.0)
            ),
            Recipe(
                name: "Quinoa Buddha Bowl",
                ingredients: ["1 cup quinoa", "Mixed vegetables", "Avocado", "Tahini", "Lemon"],
                instructions: ["Cook quinoa", "Prepare vegetables", "Make dressing", "Assemble bowl"],
                cookingTime: 30,
                servings: 2,
                difficulty: .easy,
                tags: ["Vegan", "Healthy", "Bowl"],
                nutrition: NutritionInfo(calories: 380, protein: 12.0, carbs: 55.0, fat: 14.0, fiber: 8.0)
            ),
            Recipe(
                name: "Grilled Salmon with Asparagus",
                ingredients: ["2 salmon fillets", "1 bunch asparagus", "Olive oil", "Lemon", "Garlic"],
                instructions: ["Season salmon", "Grill salmon", "Roast asparagus", "Serve together"],
                cookingTime: 20,
                servings: 2,
                difficulty: .easy,
                tags: ["Seafood", "Healthy", "Quick"],
                nutrition: NutritionInfo(calories: 420, protein: 38.0, carbs: 12.0, fat: 24.0, fiber: 4.0)
            ),
            Recipe(
                name: "Chicken Tacos",
                ingredients: ["Chicken breast", "Tortillas", "Lettuce", "Tomato", "Cheese", "Sour cream"],
                instructions: ["Season and cook chicken", "Warm tortillas", "Chop vegetables", "Assemble tacos"],
                cookingTime: 25,
                servings: 4,
                difficulty: .easy,
                tags: ["Mexican", "Quick", "Family-Friendly"],
                nutrition: NutritionInfo(calories: 380, protein: 28.0, carbs: 32.0, fat: 16.0, fiber: 3.0)
            ),
            Recipe(
                name: "Vegetable Stir Fry",
                ingredients: ["Mixed vegetables", "Soy sauce", "Ginger", "Garlic", "Rice"],
                instructions: ["Cook rice", "Stir fry vegetables", "Add sauce", "Serve over rice"],
                cookingTime: 20,
                servings: 3,
                difficulty: .easy,
                tags: ["Asian", "Vegan", "Quick"],
                nutrition: NutritionInfo(calories: 320, protein: 8.0, carbs: 58.0, fat: 6.0, fiber: 6.0)
            ),
            Recipe(
                name: "Margherita Pizza",
                ingredients: ["Pizza dough", "Tomato sauce", "Mozzarella", "Fresh basil", "Olive oil"],
                instructions: ["Roll dough", "Spread sauce", "Add cheese", "Bake at 450°F"],
                cookingTime: 35,
                servings: 4,
                difficulty: .medium,
                tags: ["Italian", "Vegetarian", "Comfort Food"],
                nutrition: NutritionInfo(calories: 480, protein: 18.0, carbs: 62.0, fat: 18.0, fiber: 3.0)
            )
        ]
        
        // Sample users
        users = [
            User(username: "ChefMike", followers: 1200, following: 340),
            User(username: "VeganVibes", followers: 890, following: 123)
        ]
        
        // Sample grocery items
        groceryItems = [
            GroceryItem(name: "Tomatoes", quantity: "2 lbs", category: "Produce", estimatedPrice: 3.50),
            GroceryItem(name: "Pasta", quantity: "1 box", category: "Pantry", estimatedPrice: 1.25),
            GroceryItem(name: "Chicken Breast", quantity: "2 lbs", category: "Meat", estimatedPrice: 8.99),
            GroceryItem(name: "Olive Oil", quantity: "1 bottle", category: "Pantry", estimatedPrice: 7.50)
        ]
        
        // Sample inventory items
        inventoryItems = [
            InventoryItem(name: "Milk", quantity: "1 gallon", expirationDate: Calendar.current.date(byAdding: .day, value: 5, to: Date()), category: "Dairy & Eggs"),
            InventoryItem(name: "Rice", quantity: "2 lbs", expirationDate: Calendar.current.date(byAdding: .month, value: 6, to: Date()), category: "Pantry"),
            InventoryItem(name: "Spinach", quantity: "1 bag", expirationDate: Calendar.current.date(byAdding: .day, value: 3, to: Date()), category: "Produce"),
            InventoryItem(name: "Chicken Breast", quantity: "1 lb", expirationDate: Calendar.current.date(byAdding: .day, value: 2, to: Date()), category: "Meat & Seafood"),
            InventoryItem(name: "Yogurt", quantity: "32 oz", expirationDate: Calendar.current.date(byAdding: .day, value: 7, to: Date()), category: "Dairy & Eggs")
        ]
        
        saveRecipes()
        saveGroceryItems()
        saveInventoryItems()
    }
    
    // MARK: - Search
    
    func searchRecipes(query: String, filters: [DietaryRestriction] = []) -> [Recipe] {
        var filteredRecipes = recipes
        
        if !query.isEmpty {
            filteredRecipes = filteredRecipes.filter { recipe in
                recipe.name.localizedCaseInsensitiveContains(query) ||
                recipe.ingredients.joined().localizedCaseInsensitiveContains(query)
            }
        }
        
        for filter in filters {
            filteredRecipes = filteredRecipes.filter { recipe in
                recipe.tags.contains(filter.rawValue)
            }
        }
        
        return filteredRecipes
    }
    
    // MARK: - Recipe Suggestions Based on Inventory
    
    func getRecipeSuggestionsFromInventory() -> [Recipe] {
        guard !inventoryItems.isEmpty else { return [] }
        
        let inventoryIngredients = Set(inventoryItems.map { $0.name.lowercased() })
        
        return recipes.sorted { recipe1, recipe2 in
            let match1 = recipe1.ingredients.filter { ingredient in
                inventoryIngredients.contains { inventoryItem in
                    ingredient.lowercased().contains(inventoryItem)
                }
            }.count
            
            let match2 = recipe2.ingredients.filter { ingredient in
                inventoryIngredients.contains { inventoryItem in
                    ingredient.lowercased().contains(inventoryItem)
                }
            }.count
            
            return match1 > match2
        }
    }
    
    // MARK: - Expiring Items
    
    func getExpiringItems(withinDays days: Int = 3) -> [InventoryItem] {
        let targetDate = Calendar.current.date(byAdding: .day, value: days, to: Date()) ?? Date()
        
        return inventoryItems.filter { item in
            guard let expirationDate = item.expirationDate else { return false }
            return expirationDate <= targetDate && expirationDate >= Date()
        }.sorted { item1, item2 in
            guard let date1 = item1.expirationDate, let date2 = item2.expirationDate else {
                return false
            }
            return date1 < date2
        }
    }
}
