////
////  AddMealView.swift
////  Ceres0.1
////
////  Created by Faith Agboola on 12/24/25.
////
//
//
////
////  AddMealView.swift
////  Ceres0.1
////
////  View to add a meal from user's recipes
////
//
//import SwiftUI
//
//struct AddMealView: View {
//    @Environment(\.dismiss) private var dismiss
//    @EnvironmentObject var recipeStore: RecipeStore
//    
//    let dayIndex: Int
//    let mealType: MealType
//    @ObservedObject var viewModel: MealPlanViewModel
//    
//    @State private var searchText = ""
//    
//    var filteredRecipes: [Recipe] {
//        if searchText.isEmpty {
//            return recipeStore.recipes
//        } else {
//            return recipeStore.recipes.filter { recipe in
//                recipe.name.localizedCaseInsensitiveContains(searchText)
//            }
//        }
//    }
//    
//    var body: some View {
//        NavigationView {
//            Group {
//                if recipeStore.recipes.isEmpty {
//                    emptyState
//                } else {
//                    recipeList
//                }
//            }
//            .searchable(text: $searchText, prompt: "Search recipes")
//            .navigationTitle("Add \(mealType.rawValue)")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    Button("Cancel") {
//                        dismiss()
//                    }
//                }
//            }
//        }
//    }
//    
//    // MARK: - Recipe List
//    
//    private var recipeList: some View {
//        List {
//            Section("Your Recipes") {
//                ForEach(filteredRecipes) { recipe in
//                    Button(action: {
//                        addRecipe(recipe)
//                    }) {
//                        HStack {
//                            VStack(alignment: .leading, spacing: 4) {
//                                Text(recipe.name)
//                                    .font(.headline)
//                                    .foregroundColor(.primary)
//                                
//                                HStack {
//                                    Image(systemName: "clock")
//                                        .font(.caption)
//                                    Text("\(recipe.cookingTime) min")
//                                        .font(.caption)
//                                    
//                                    Text("•")
//                                    
//                                    Image(systemName: "person.2")
//                                        .font(.caption)
//                                    Text("\(recipe.servings) servings")
//                                        .font(.caption)
//                                }
//                                .foregroundColor(.secondary)
//                            }
//                            
//                            Spacer()
//                            
//                            Image(systemName: "plus.circle.fill")
//                                .foregroundColor(.orange)
//                                .font(.title2)
//                        }
//                        .padding(.vertical, 4)
//                    }
//                }
//            }
//            
//            if filteredRecipes.isEmpty && !searchText.isEmpty {
//                Section {
//                    Text("No recipes found for '\(searchText)'")
//                        .foregroundColor(.secondary)
//                }
//            }
//        }
//    }
//    
//    // MARK: - Empty State
//    
//    private var emptyState: some View {
//        VStack(spacing: 20) {
//            Image(systemName: "book.closed")
//                .font(.system(size: 60))
//                .foregroundColor(.secondary)
//            
//            Text("No Recipes Yet")
//                .font(.title2)
//                .fontWeight(.semibold)
//            
//            Text("Create some recipes first to add them to your meal plan")
//                .font(.subheadline)
//                .foregroundColor(.secondary)
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 40)
//            
//            Button(action: {
//                dismiss()
//            }) {
//                Text("Got It")
//                    .fontWeight(.semibold)
//                    .foregroundColor(.white)
//                    .frame(width: 200)
//                    .padding()
//                    .background(Color.orange)
//                    .cornerRadius(12)
//            }
//        }
//        .padding()
//    }
//    
//    // MARK: - Add Recipe
//    
//    private func addRecipe(_ recipe: Recipe) {
//        let meal = MealSlot(
//            recipeName: recipe.name,
//            recipeId: recipe.id,
//            author: "You",
//            cookingTime: recipe.cookingTime,
//            servings: recipe.servings
//        )
//        
//        viewModel.addMeal(dayIndex: dayIndex, mealType: mealType, meal: meal)
//        dismiss()
//    }
//}
//
//// MARK: - Preview
//
//#Preview {
//    AddMealView(
//        dayIndex: 0,
//        mealType: .breakfast,
//        viewModel: MealPlanViewModel()
//    )
//    .environmentObject(RecipeStore())
//}
