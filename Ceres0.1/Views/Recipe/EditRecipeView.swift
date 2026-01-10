//
//  EditRecipeView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 10/1/25.
//


import SwiftUI

struct EditRecipeView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    
    let recipe: Recipe
    
    // Basic Info
    @State private var name: String
    @State private var cookingTime: Int
    @State private var servings: Int
    @State private var difficulty: Recipe.Difficulty
    
    // Ingredients
    @State private var ingredients: [String]
    
    // Instructions
    @State private var instructions: [String]
    
    // Tags
    @State private var selectedTags: [String]
    @State private var showingTagSheet = false
    
    // Nutrition
    @State private var calories: String
    @State private var protein: String
    @State private var carbs: String
    @State private var fat: String
    @State private var fiber: String
    
    // Validation
    @State private var showingValidationAlert = false
    @State private var validationMessage = ""
    
    // Initialize with existing recipe data
    init(recipe: Recipe) {
        self.recipe = recipe
        _name = State(initialValue: recipe.name)
        _cookingTime = State(initialValue: recipe.cookingTime)
        _servings = State(initialValue: recipe.servings)
        _difficulty = State(initialValue: recipe.difficulty)
        _ingredients = State(initialValue: recipe.ingredients)
        _instructions = State(initialValue: recipe.instructions)
        _selectedTags = State(initialValue: recipe.tags)
        _calories = State(initialValue: String(recipe.nutrition.calories))
        _protein = State(initialValue: String(recipe.nutrition.protein))
        _carbs = State(initialValue: String(recipe.nutrition.carbs))
        _fat = State(initialValue: String(recipe.nutrition.fat))
        _fiber = State(initialValue: String(recipe.nutrition.fiber))
    }
    
    var body: some View {
        NavigationView {
            Form {
                // Basic Information Section
                Section(header: Text("Basic Information")) {
                    TextField("Recipe Name", text: $name)
                        .autocapitalization(.words)
                    
                    HStack {
                        Text("Cooking Time")
                        Spacer()
                        TextField("Minutes", value: $cookingTime, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                        Text("min")
                            .foregroundColor(.secondary)
                    }
                    
                    Stepper("Servings: \(servings)", value: $servings, in: 1...20)
                    
                    Picker("Difficulty", selection: $difficulty) {
                        ForEach(Recipe.Difficulty.allCases, id: \.self) { diff in
                            Text(diff.rawValue).tag(diff)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                // Ingredients Section
                Section(header: HStack {
                    Text("Ingredients")
                    Spacer()
                    Button(action: addIngredient) {
                        Label("Add", systemImage: "plus.circle.fill")
                            .font(.caption)
                    }
                }) {
                    ForEach(ingredients.indices, id: \.self) { index in
                        HStack {
                            TextField("e.g., 2 cups flour", text: $ingredients[index])
                            
                            if ingredients.count > 1 {
                                Button(action: { removeIngredient(at: index) }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                }
                
                // Instructions Section
                Section(header: HStack {
                    Text("Instructions")
                    Spacer()
                    Button(action: addInstruction) {
                        Label("Add Step", systemImage: "plus.circle.fill")
                            .font(.caption)
                    }
                }) {
                    ForEach(instructions.indices, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Step \(index + 1)")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                            
                            HStack(alignment: .top) {
                                TextEditor(text: $instructions[index])
                                    .frame(minHeight: 60)
                                
                                if instructions.count > 1 {
                                    Button(action: { removeInstruction(at: index) }) {
                                        Image(systemName: "minus.circle.fill")
                                            .foregroundColor(.red)
                                    }
                                    .padding(.top, 8)
                                }
                            }
                        }
                    }
                }
                
                // Tags Section
                Section(header: Text("Tags & Categories")) {
                    Button(action: { showingTagSheet = true }) {
                        HStack {
                            Text("Select Tags")
                            Spacer()
                            Text("\(selectedTags.count) selected")
                                .foregroundColor(.secondary)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if !selectedTags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(selectedTags, id: \.self) { tag in
                                    TagBadge(tag: tag) {
                                        selectedTags.removeAll { $0 == tag }
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Nutrition Section
                Section(header: Text("Nutrition (per serving)")) {
                    HStack {
                        Text("Calories")
                        Spacer()
                        TextField("0", text: $calories)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                        Text("kcal")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Protein")
                        Spacer()
                        TextField("0", text: $protein)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                        Text("g")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Carbs")
                        Spacer()
                        TextField("0", text: $carbs)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                        Text("g")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Fat")
                        Spacer()
                        TextField("0", text: $fat)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                        Text("g")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Fiber")
                        Spacer()
                        TextField("0", text: $fiber)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 60)
                        Text("g")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Edit Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveRecipe()
                    }
                    .fontWeight(.semibold)
                    .disabled(name.isEmpty)
                }
            }
            .sheet(isPresented: $showingTagSheet) {
                TagSelectionView(selectedTags: $selectedTags)
            }
            .alert("Validation Error", isPresented: $showingValidationAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(validationMessage)
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func addIngredient() {
        ingredients.append("")
    }
    
    private func removeIngredient(at index: Int) {
        ingredients.remove(at: index)
    }
    
    private func addInstruction() {
        instructions.append("")
    }
    
    private func removeInstruction(at index: Int) {
        instructions.remove(at: index)
    }
    
    private func saveRecipe() {
        // Validation
        guard !name.isEmpty else {
            validationMessage = "Please enter a recipe name"
            showingValidationAlert = true
            return
        }
        
        let cleanedIngredients = ingredients.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        guard !cleanedIngredients.isEmpty else {
            validationMessage = "Please add at least one ingredient"
            showingValidationAlert = true
            return
        }
        
        let cleanedInstructions = instructions.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        guard !cleanedInstructions.isEmpty else {
            validationMessage = "Please add at least one instruction step"
            showingValidationAlert = true
            return
        }
        
        // Create nutrition info
        let nutrition = NutritionInfo(
            calories: Int(calories) ?? 0,
            protein: Double(protein) ?? 0.0,
            carbs: Double(carbs) ?? 0.0,
            fat: Double(fat) ?? 0.0,
            fiber: Double(fiber) ?? 0.0
        )
        
        // Create updated recipe with same ID
        var updatedRecipe = Recipe(
            name: name,
            ingredients: cleanedIngredients,
            instructions: cleanedInstructions,
            cookingTime: cookingTime,
            servings: servings,
            difficulty: difficulty,
            tags: selectedTags,
            nutrition: nutrition
        )
        
        // Preserve original recipe properties
        updatedRecipe.id = recipe.id
        updatedRecipe.isLiked = recipe.isLiked
        updatedRecipe.isSaved = recipe.isSaved
        updatedRecipe.author = recipe.author
        updatedRecipe.imageURL = recipe.imageURL
        updatedRecipe.createdAt = recipe.createdAt
        
        // Update in store
        recipeStore.updateRecipe(updatedRecipe)
        
        // Dismiss view
        dismiss()
    }
}

// MARK: - Preview
struct EditRecipeView_Previews: PreviewProvider {
    static var previews: some View {
        EditRecipeView(recipe: Recipe(
            name: "Test Recipe",
            ingredients: ["Ingredient 1"],
            instructions: ["Step 1"],
            cookingTime: 30,
            servings: 4,
            difficulty: .medium,
            tags: ["Test"],
            nutrition: NutritionInfo(calories: 500, protein: 20, carbs: 50, fat: 15, fiber: 5)
        ))
        .environment(RecipeStore())
    }
}
