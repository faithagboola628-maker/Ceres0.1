//
//  RecipeDetailView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI

struct RecipeDetailView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    
    let recipe: Recipe
    
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    @State private var currentRecipe: Recipe
    
    init(recipe: Recipe) {
        self.recipe = recipe
        _currentRecipe = State(initialValue: recipe)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header Image
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 250)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                    )
                
                VStack(alignment: .leading, spacing: 15) {
                    // Title and Actions
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(currentRecipe.name)
                                .font(.title)
                                .fontWeight(.bold)
                            
                            HStack(spacing: 16) {
                                Label("\(currentRecipe.cookingTime) min", systemImage: "clock")
                                Label("\(currentRecipe.servings) servings", systemImage: "person.2")
                                Label(currentRecipe.difficulty.rawValue, systemImage: "star")
                            }
                            .font(.caption)
                            .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 12) {
                            Button(action: {
                                recipeStore.toggleLike(currentRecipe)
                                updateCurrentRecipe()
                            }) {
                                Image(systemName: currentRecipe.isLiked ? "heart.fill" : "heart")
                                    .foregroundColor(currentRecipe.isLiked ? .red : .primary)
                                    .font(.title2)
                            }
                            
                            Button(action: {
                                recipeStore.toggleSave(currentRecipe)
                                updateCurrentRecipe()
                            }) {
                                Image(systemName: currentRecipe.isSaved ? "bookmark.fill" : "bookmark")
                                    .foregroundColor(currentRecipe.isSaved ? .blue : .primary)
                                    .font(.title2)
                            }
                        }
                    }
                    
                    // Tags
                    if !currentRecipe.tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(currentRecipe.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(AppColors.primary.opacity(0.1))
                                        .foregroundColor(AppColors.primary)
                                        .cornerRadius(15)
                                }
                            }
                        }
                    }
                    
                    // Nutrition Info
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Nutrition (per serving)")
                            .font(.headline)
                        
                        HStack(spacing: 0) {
                            NutritionItem(label: "Calories", value: "\(currentRecipe.nutrition.calories)")
                            NutritionItem(label: "Protein", value: "\(Int(currentRecipe.nutrition.protein))g")
                            NutritionItem(label: "Carbs", value: "\(Int(currentRecipe.nutrition.carbs))g")
                            NutritionItem(label: "Fat", value: "\(Int(currentRecipe.nutrition.fat))g")
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    
                    Divider()
                    
                    // Ingredients
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ingredients")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        ForEach(currentRecipe.ingredients, id: \.self) { ingredient in
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: "circle.fill")
                                    .font(.system(size: 6))
                                    .foregroundColor(AppColors.primary)
                                    .padding(.top, 6)
                                Text(ingredient)
                                    .font(.body)
                                Spacer()
                            }
                            .padding(.vertical, 2)
                        }
                    }
                    
                    Divider()
                    
                    // Instructions
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Instructions")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        ForEach(Array(currentRecipe.instructions.enumerated()), id: \.offset) { index, instruction in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(index + 1)")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .frame(width: 28, height: 28)
                                    .background(AppColors.primary)
                                    .clipShape(Circle())
                                
                                Text(instruction)
                                    .font(.body)
                                    .fixedSize(horizontal: false, vertical: true)
                                
                                Spacer()
                            }
                            .padding(.vertical, 8)
                        }
                    }
                    
                    Divider()
                    
                    // Action Buttons
                    VStack(spacing: 12) {
                        Button(action: {
                            // TODO: Add to meal plan
                        }) {
                            HStack {
                                Image(systemName: "calendar.badge.plus")
                                Text("Add to Meal Plan")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppColors.primary)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        
                        Button(action: {
                            addIngredientsToGroceryList()
                        }) {
                            HStack {
                                Image(systemName: "cart.badge.plus")
                                Text("Add Ingredients to Grocery List")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppColors.primary)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { showingEditSheet = true }) {
                        Label("Edit Recipe", systemImage: "pencil")
                    }
                    
                    Button(role: .destructive, action: { showingDeleteAlert = true }) {
                        Label("Delete Recipe", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditRecipeView(recipe: currentRecipe)
        }
        .alert("Delete Recipe?", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                recipeStore.deleteRecipe(currentRecipe)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete '\(currentRecipe.name)'? This action cannot be undone.")
        }
        .onChange(of: showingEditSheet) { _, isShowing in
            if !isShowing {
                updateCurrentRecipe()
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func updateCurrentRecipe() {
        if let updated = recipeStore.recipes.first(where: { $0.id == recipe.id }) {
            currentRecipe = updated
        }
    }
    
    private func addIngredientsToGroceryList() {
        for ingredient in currentRecipe.ingredients {
            let item = GroceryItem(
                name: ingredient,
                quantity: "",
                category: "From Recipe",
                isCompleted: false,
                estimatedPrice: nil
            )
            recipeStore.groceryItems.append(item)
        }
        recipeStore.saveGroceryList()
        
        // Show confirmation (optional - you could add a toast notification here)
        print("Added \(currentRecipe.ingredients.count) ingredients to grocery list")
    }
}



// MARK: - Preview

#Preview {
    NavigationView {
        RecipeDetailView(recipe: Recipe(
            name: "Spaghetti Carbonara",
            ingredients: ["400g spaghetti", "200g pancetta", "4 eggs", "100g parmesan", "Black pepper"],
            instructions: ["Boil pasta in salted water", "Cook pancetta until crispy", "Mix eggs and cheese", "Combine all ingredients"],
            cookingTime: 25,
            servings: 4,
            difficulty: .medium,
            tags: ["Italian", "Quick", "Comfort Food"],
            nutrition: NutritionInfo(calories: 520, protein: 24.0, carbs: 45.0, fat: 28.0, fiber: 2.0)
        ))
    }
    .environment(RecipeStore())
}
