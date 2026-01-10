//
//  AddRecipeView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 10/1/25.
//


import SwiftUI
import UIKit
import FirebaseStorage
import FirebaseAuth

struct AddRecipeView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    
    // Basic Info
    @State private var name: String = ""
    @State private var cookingTime: Int = 30
    @State private var servings: Int = 4
    @State private var difficulty: Recipe.Difficulty = .medium
    
    // Ingredients
    @State private var ingredients: [String] = [""]
    
    // Instructions
    @State private var instructions: [String] = [""]
    
    // Tags
    @State private var selectedTags: [String] = []
    @State private var showingTagSheet = false
    
    // Nutrition
    @State private var calories: String = "0"
    @State private var protein: String = "0"
    @State private var carbs: String = "0"
    @State private var fat: String = "0"
    @State private var fiber: String = "0"
    
    // Image
    @State private var selectedImage: UIImage?
    @State private var imageURL: URL?
    @State private var showImagePicker = false
    @State private var isUploadingImage = false
    
    // Validation
    @State private var showingValidationAlert = false
    @State private var validationMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                // Recipe Photo Section
                Section(header: Text("Recipe Photo")) {
                    if let selectedImage = selectedImage {
                        VStack(spacing: 12) {
                            Image(uiImage: selectedImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 200)
                                .frame(maxWidth: .infinity)
                                .clipped()
                                .cornerRadius(12)
                            
                            if isUploadingImage {
                                HStack {
                                    ProgressView()
                                    Text("Uploading...")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            } else if let imageURL = imageURL {
                                Text("Photo uploaded successfully")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                            
                            Button(action: { showImagePicker = true }) {
                                HStack {
                                    Image(systemName: "photo")
                                    Text("Change Photo")
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                        }
                    } else {
                        Button(action: { showImagePicker = true }) {
                            HStack {
                                Image(systemName: "photo.badge.plus")
                                Text("Add Recipe Photo")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                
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
            .navigationTitle("Add Recipe")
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
                    .disabled(name.isEmpty || isUploadingImage)
                }
            }
            .sheet(isPresented: $showImagePicker) {
                UIKitImagePicker(image: $selectedImage) { image in
                    isUploadingImage = true
                    uploadImageToFirebase(image: image) { url in
                        isUploadingImage = false
                        if let url = url {
                            imageURL = url
                            print("Image uploaded successfully: \(url.absoluteString)")
                        } else {
                            // Show error if upload fails
                            validationMessage = "Failed to upload image. Please try again."
                            showingValidationAlert = true
                        }
                    }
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
        
        // Create recipe with image URL
        let newRecipe = Recipe(
            name: name,
            ingredients: cleanedIngredients,
            instructions: cleanedInstructions,
            cookingTime: cookingTime,
            servings: servings,
            difficulty: difficulty,
            tags: selectedTags,
            nutrition: nutrition,
            imageURL: imageURL?.absoluteString
        )
        
        // Save to store
        recipeStore.addRecipe(newRecipe)
        
        // Dismiss view
        dismiss()
    }
}

// MARK: - Supporting Views

struct TagBadge: View {
    let tag: String
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 4) {
            Text(tag)
                .font(.caption)
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption2)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.blue.opacity(0.1))
        .foregroundColor(.blue)
        .cornerRadius(12)
    }
}

struct TagSelectionView: View {
    @Binding var selectedTags: [String]
    @Environment(\.dismiss) private var dismiss
    
    let availableTags = [
        "Italian", "Mexican", "Asian", "American", "Mediterranean",
        "Quick", "Easy", "Comfort Food", "Healthy", "Low Carb",
        "Vegan", "Vegetarian", "Gluten-Free", "Dairy-Free",
        "Breakfast", "Lunch", "Dinner", "Dessert", "Snack",
        "Appetizer", "Main Course", "Side Dish", "Soup", "Salad",
        "Baking", "Grilling", "One Pot", "Slow Cooker"
    ]
    
    var body: some View {
        NavigationView {
            List {
                ForEach(availableTags, id: \.self) { tag in
                    HStack {
                        Text(tag)
                        Spacer()
                        if selectedTags.contains(tag) {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if selectedTags.contains(tag) {
                            selectedTags.removeAll { $0 == tag }
                        } else {
                            selectedTags.append(tag)
                        }
                    }
                }
            }
            .navigationTitle("Select Tags")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Preview
struct AddRecipeView_Previews: PreviewProvider {
    static var previews: some View {
        AddRecipeView()
            .environment(RecipeStore())
    }
}
