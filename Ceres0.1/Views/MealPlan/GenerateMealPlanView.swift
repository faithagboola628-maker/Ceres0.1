////
////  GenerateMealPlanView.swift
////  Ceres0.1
////
////  Created by Faith Agboola on 12/24/25.
////
//
//
////
////  GenerateMealPlanView.swift
////  Ceres0.1
////
////  AI-powered meal plan generation
////
//
//import SwiftUI
//
//struct GenerateMealPlanView: View {
//    @Environment(\.dismiss) private var dismiss
//    @EnvironmentObject var recipeStore: RecipeStore
//    @ObservedObject var viewModel: MealPlanViewModel
//    @StateObject private var geminiService = GeminiService()
//    
//    @State private var numberOfDays = 7
//    @State private var mealsPerDay = 3
//    @State private var includedMeals: Set<MealType> = [.breakfast, .lunch, .dinner]
//    @State private var useInventory = true
//    @State private var isGenerating = false
//    @State private var errorMessage: String?
//    
//    var body: some View {
//        NavigationView {
//            Form {
//                planSettingsSection
//                
//                includeMealsSection
//                
//                inventorySection
//                
//                generateSection
//            }
//            .navigationTitle("Generate Meal Plan")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    Button("Cancel") {
//                        dismiss()
//                    }
//                }
//            }
//            .alert("Error", isPresented: .constant(errorMessage != nil)) {
//                Button("OK") {
//                    errorMessage = nil
//                }
//            } message: {
//                if let error = errorMessage {
//                    Text(error)
//                }
//            }
//        }
//    }
//    
//    // MARK: - Plan Settings Section
//    
//    private var planSettingsSection: some View {
//        Section {
//            Stepper("Number of days: \(numberOfDays)", value: $numberOfDays, in: 1...7)
//            
//            Picker("Meals per day", selection: $mealsPerDay) {
//                Text("2 meals").tag(2)
//                Text("3 meals").tag(3)
//                Text("4 meals (+ snack)").tag(4)
//            }
//        }
//    }
//    
//    // MARK: - Include Meals Section
//    
//    private var includeMealsSection: some View {
//        Section("Include Meals") {
//            Toggle("Breakfast", isOn: Binding(
//                get: { includedMeals.contains(.breakfast) },
//                set: { if $0 { includedMeals.insert(.breakfast) } else { includedMeals.remove(.breakfast) } }
//            ))
//            
//            Toggle("Lunch", isOn: Binding(
//                get: { includedMeals.contains(.lunch) },
//                set: { if $0 { includedMeals.insert(.lunch) } else { includedMeals.remove(.lunch) } }
//            ))
//            
//            Toggle("Dinner", isOn: Binding(
//                get: { includedMeals.contains(.dinner) },
//                set: { if $0 { includedMeals.insert(.dinner) } else { includedMeals.remove(.dinner) } }
//            ))
//            
//            Toggle("Snack", isOn: Binding(
//                get: { includedMeals.contains(.snack) },
//                set: { if $0 { includedMeals.insert(.snack) } else { includedMeals.remove(.snack) } }
//            ))
//        }
//    }
//    
//    // MARK: - Inventory Section
//    
//    private var inventorySection: some View {
//        Section {
//            Toggle("Use items from my pantry", isOn: $useInventory)
//            
//            if useInventory {
//                HStack {
//                    Image(systemName: "checkmark.circle.fill")
//                        .foregroundColor(.green)
//                    Text("\(recipeStore.inventoryItems.count) items in pantry")
//                        .font(.caption)
//                        .foregroundColor(.secondary)
//                }
//            }
//        } footer: {
//            if useInventory && recipeStore.inventoryItems.isEmpty {
//                Text("Add items to your pantry first for personalized meal plans")
//            }
//        }
//    }
//    
//    // MARK: - Generate Section
//    
//    private var generateSection: some View {
//        Section {
//            Button(action: {
//                generateMealPlan()
//            }) {
//                if isGenerating {
//                    HStack {
//                        Spacer()
//                        ProgressView()
//                        Text("Generating...")
//                            .padding(.leading, 8)
//                        Spacer()
//                    }
//                } else {
//                    Text("Generate Meal Plan")
//                        .frame(maxWidth: .infinity)
//                        .fontWeight(.semibold)
//                }
//            }
//            .disabled(isGenerating || includedMeals.isEmpty)
//        } footer: {
//            Text("AI will create a \(numberOfDays)-day meal plan with \(includedMeals.count) meal\(includedMeals.count == 1 ? "" : "s") per day")
//                .font(.caption)
//        }
//    }
//    
//    // MARK: - Generate Logic
//    
//    private func generateMealPlan() {
//        isGenerating = true
//        errorMessage = nil
//        
//        Task {
//            do {
//                // Build prompt for AI
//                var inventoryText = ""
//                if useInventory && !recipeStore.inventoryItems.isEmpty {
//                    let items = recipeStore.inventoryItems.map { $0.name }.joined(separator: ", ")
//                    inventoryText = "Available ingredients in pantry: \(items)\n\nPrioritize recipes using these ingredients.\n\n"
//                }
//                
//                let mealTypes = includedMeals.map { $0.rawValue }.joined(separator: ", ")
//                
//                let prompt = """
//                \(inventoryText)Generate a \(numberOfDays)-day meal plan with meals for: \(mealTypes).
//                
//                For each meal provide:
//                - Recipe name (simple, home-cooked meals)
//                - Cooking time in minutes
//                - Number of servings (default 2)
//                
//                Make the meals varied and balanced. Include different cuisines and cooking methods.
//                Keep cooking times reasonable (under 45 minutes for most meals).
//                
//                Return as JSON array of days:
//                {
//                  "days": [
//                    {
//                      "breakfast": { "name": "Fluffy Pancakes", "time": 15, "servings": 2 },
//                      "lunch": { "name": "Greek Salad", "time": 10, "servings": 2 },
//                      "dinner": { "name": "Chicken Stir Fry", "time": 30, "servings": 2 }
//                    }
//                  ]
//                }
//                
//                Include \(numberOfDays) days total. Only include meals for: \(mealTypes).
//                """
//                
//                let response = try await geminiService.getResponse(prompt: prompt)
//                // Parse and populate meal plan
//                parseMealPlanResponse(response)
//                
//                await MainActor.run {
//                    isGenerating = false
//                    dismiss()
//                }
//            } catch {
//                await MainActor.run {
//                    errorMessage = "Failed to generate meal plan: \(error.localizedDescription)"
//                    isGenerating = false
//                }
//            }
//        }
//    }
//    
//    private func parseMealPlanResponse(_ response: String) {
//        // Clean response
//        var cleanedResponse = response
//            .trimmingCharacters(in: .whitespacesAndNewlines)
//            .replacingOccurrences(of: "```json", with: "")
//            .replacingOccurrences(of: "```", with: "")
//            .trimmingCharacters(in: .whitespacesAndNewlines)
//        
//        // Extract JSON
//        if let jsonStart = cleanedResponse.firstIndex(of: "{"),
//           let jsonEnd = cleanedResponse.lastIndex(of: "}") {
//            cleanedResponse = String(cleanedResponse[jsonStart...jsonEnd])
//        }
//        
//        guard let jsonData = cleanedResponse.data(using: .utf8),
//              let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
//              let daysArray = json["days"] as? [[String: [String: Any]]] else {
//            errorMessage = "Failed to parse meal plan"
//            return
//        }
//        
//        // Update current meal plan
//        guard var currentPlan = viewModel.currentMealPlan else { return }
//        
//        for (index, dayData) in daysArray.enumerated() {
//            guard index < currentPlan.days.count else { break }
//            
//            // Parse breakfast
//            if includedMeals.contains(.breakfast),
//               let breakfastData = dayData["breakfast"] as? [String: Any],
//               let name = breakfastData["name"] as? String {
//                let time = breakfastData["time"] as? Int ?? 20
//                let servings = breakfastData["servings"] as? Int ?? 2
//                currentPlan.days[index].breakfast = MealSlot(
//                    recipeName: name,
//                    cookingTime: time,
//                    servings: servings
//                )
//            }
//            
//            // Parse lunch
//            if includedMeals.contains(.lunch),
//               let lunchData = dayData["lunch"] as? [String: Any],
//               let name = lunchData["name"] as? String {
//                let time = lunchData["time"] as? Int ?? 20
//                let servings = lunchData["servings"] as? Int ?? 2
//                currentPlan.days[index].lunch = MealSlot(
//                    recipeName: name,
//                    cookingTime: time,
//                    servings: servings
//                )
//            }
//            
//            // Parse dinner
//            if includedMeals.contains(.dinner),
//               let dinnerData = dayData["dinner"] as? [String: Any],
//               let name = dinnerData["name"] as? String {
//                let time = dinnerData["time"] as? Int ?? 30
//                let servings = dinnerData["servings"] as? Int ?? 2
//                currentPlan.days[index].dinner = MealSlot(
//                    recipeName: name,
//                    cookingTime: time,
//                    servings: servings
//                )
//            }
//            
//            // Parse snack
//            if includedMeals.contains(.snack),
//               let snackData = dayData["snack"] as? [String: Any],
//               let name = snackData["name"] as? String {
//                let time = snackData["time"] as? Int ?? 10
//                let servings = snackData["servings"] as? Int ?? 1
//                currentPlan.days[index].snack = MealSlot(
//                    recipeName: name,
//                    cookingTime: time,
//                    servings: servings
//                )
//            }
//        }
//        
//        // Save updated plan
//        if let index = viewModel.mealPlans.firstIndex(where: { $0.id == currentPlan.id }) {
//            viewModel.mealPlans[index] = currentPlan
//            viewModel.currentMealPlan = currentPlan
//        }
//    }
//}
//
//// MARK: - Preview
//
//#Preview {
//    GenerateMealPlanView(viewModel: MealPlanViewModel())
//        .environmentObject(RecipeStore())
//}
