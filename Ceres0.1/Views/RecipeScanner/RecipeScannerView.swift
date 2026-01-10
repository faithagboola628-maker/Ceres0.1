//
//  RecipeScannerView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 10/13/25.
//


import SwiftUI
import VisionKit
import Vision

struct RecipeScannerView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var scannerMode: ScannerMode = .choose
    @State private var showingCamera = false
    @State private var showingImagePicker = false
    @State private var scannedImage: UIImage?
    @State private var extractedText = ""
    @State private var isProcessing = false
    @State private var showingRecipeEditor = false
    @State private var parsedRecipe: ParsedRecipeData?
    
    enum ScannerMode {
        case choose
        case camera
        case photo
        case url
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if scannerMode == .choose {
                    // Choose scan method
                    VStack(spacing: 20) {
                        Image(systemName: "camera.viewfinder")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Text("Scan Recipe")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Choose how you want to add your recipe")
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        VStack(spacing: 12) {
                            ScanOptionButton(
                                icon: "camera.fill",
                                title: "Take Photo",
                                subtitle: "Scan recipe from cookbook or card",
                                color: .blue
                            ) {
                                scannerMode = .camera
                                showingCamera = true
                            }
                            
                            ScanOptionButton(
                                icon: "photo.fill",
                                title: "Choose Photo",
                                subtitle: "Select from your photo library",
                                color: .green
                            ) {
                                scannerMode = .photo
                                showingImagePicker = true
                            }
                            
                            ScanOptionButton(
                                icon: "link",
                                title: "Import from URL",
                                subtitle: "Paste a recipe website link",
                                color: .orange
                            ) {
                                scannerMode = .url
                            }
                        }
                        .padding(.horizontal)
                    }
                } else if scannerMode == .url {
                    // URL Import
                    URLImportView(onBack: { scannerMode = .choose })
                        .environment(recipeStore)
                } else if isProcessing {
                    // Processing
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Scanning recipe...")
                            .font(.headline)
                        Text("Using AI to extract ingredients and instructions")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else if let image = scannedImage {
                    // Show scanned image and text
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .cornerRadius(12)
                            
                            if !extractedText.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Extracted Text")
                                        .font(.headline)
                                    
                                    Text(extractedText)
                                        .font(.caption)
                                        .padding()
                                        .background(Color(.systemGray6))
                                        .cornerRadius(8)
                                }
                                
                                Button(action: {
                                    parseRecipe(from: extractedText)
                                }) {
                                    HStack {
                                        Image(systemName: "wand.and.stars")
                                        Text("Create Recipe from Text")
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                                }
                            } else {
                                Text("No text detected. Try taking another photo with better lighting.")
                                    .foregroundColor(.secondary)
                                    .italic()
                            }
                            
                            Button("Try Again") {
                                scannedImage = nil
                                extractedText = ""
                                scannerMode = .choose
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.systemGray5))
                            .foregroundColor(.primary)
                            .cornerRadius(12)
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Scan Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingCamera) {
                ImagePicker(sourceType: .camera, selectedImage: $scannedImage)
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(sourceType: .photoLibrary, selectedImage: $scannedImage)
            }
            .sheet(isPresented: $showingRecipeEditor) {
                if let parsed = parsedRecipe {
                    ScannedRecipeEditorView(parsedData: parsed)
                }
            }
            .onChange(of: scannedImage) { _, newImage in
                if let image = newImage {
                    recognizeText(in: image)
                }
            }
        }
    }
    
    private func recognizeText(in image: UIImage) {
        guard let cgImage = image.cgImage else { return }
        
        isProcessing = true
        
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        let request = VNRecognizeTextRequest { request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation],
                  error == nil else {
                isProcessing = false
                return
            }
            
            let recognizedStrings = observations.compactMap { observation in
                observation.topCandidates(1).first?.string
            }
            
            DispatchQueue.main.async {
                extractedText = recognizedStrings.joined(separator: "\n")
                isProcessing = false
            }
        }
        
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            try? requestHandler.perform([request])
        }
    }
    
    private func parseRecipe(from text: String) {
        // Simple parsing logic - you can make this more sophisticated
        let lines = text.components(separatedBy: .newlines).filter { !$0.isEmpty }
        
        var name = "Scanned Recipe"
        var ingredients: [String] = []
        var instructions: [String] = []
        var isIngredientsSection = false
        var isInstructionsSection = false
        
        for line in lines {
            let lowercased = line.lowercased()
            
            // Detect sections
            if lowercased.contains("ingredient") {
                isIngredientsSection = true
                isInstructionsSection = false
                continue
            } else if lowercased.contains("instruction") || lowercased.contains("direction") || lowercased.contains("step") {
                isIngredientsSection = false
                isInstructionsSection = true
                continue
            }
            
            // Try to detect recipe name (usually first non-empty line)
            if name == "Scanned Recipe" && line.count < 50 && !line.starts(with: "-") {
                name = line
                continue
            }
            
            // Parse ingredients
            if isIngredientsSection {
                if line.first?.isNumber == true || line.starts(with: "-") || line.starts(with: "•") {
                    ingredients.append(line.trimmingCharacters(in: CharacterSet(charactersIn: "-•").union(.whitespaces)))
                }
            }
            
            // Parse instructions
            if isInstructionsSection {
                if line.first?.isNumber == true || line.starts(with: "-") {
                    instructions.append(line.trimmingCharacters(in: CharacterSet(charactersIn: "-•").union(.whitespaces)))
                } else if !line.isEmpty {
                    instructions.append(line)
                }
            }
        }
        
        // If no sections detected, try to infer
        if ingredients.isEmpty && instructions.isEmpty {
            let allLines = lines.dropFirst() // Skip title
            let midpoint = allLines.count / 2
            ingredients = Array(allLines.prefix(midpoint))
            instructions = Array(allLines.suffix(from: midpoint))
        }
        
        parsedRecipe = ParsedRecipeData(
            name: name,
            ingredients: ingredients.isEmpty ? ["Add ingredients manually"] : ingredients,
            instructions: instructions.isEmpty ? ["Add instructions manually"] : instructions
        )
        
        showingRecipeEditor = true
    }
}

// MARK: - Supporting Views

struct ScanOptionButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 50, height: 50)
                    .background(color)
                    .cornerRadius(12)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
    }
}


// MARK: - Scanned Recipe Editor

struct ScannedRecipeEditorView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String
    @State private var ingredients: [String]
    @State private var instructions: [String]
    @State private var cookingTime: Int
    @State private var servings: Int
    @State private var difficulty: Recipe.Difficulty = .medium
    @State private var calories: Int
    @State private var tags: [String]
    
    init(parsedData: ParsedRecipeData) {
        _name = State(initialValue: parsedData.name)
        _ingredients = State(initialValue: parsedData.ingredients)
        _instructions = State(initialValue: parsedData.instructions)
        _cookingTime = State(initialValue: parsedData.cookingTime ?? 30)
        _servings = State(initialValue: parsedData.servings ?? 4)
        _calories = State(initialValue: parsedData.nutrition?.calories ?? 0)
        _tags = State(initialValue: parsedData.tags)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Recipe Name") {
                    TextField("Name", text: $name)
                }
                
                Section("Basic Info") {
                    Stepper("Cooking Time: \(cookingTime) min", value: $cookingTime, in: 5...300, step: 5)
                    Stepper("Servings: \(servings)", value: $servings, in: 1...20)
                    Picker("Difficulty", selection: $difficulty) {
                        ForEach(Recipe.Difficulty.allCases, id: \.self) { diff in
                            Text(diff.rawValue).tag(diff)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Ingredients") {
                    ForEach(ingredients.indices, id: \.self) { index in
                        TextField("Ingredient", text: $ingredients[index])
                    }
                }
                
                Section("Instructions") {
                    ForEach(instructions.indices, id: \.self) { index in
                        TextEditor(text: $instructions[index])
                            .frame(minHeight: 60)
                    }
                }
            }
            .navigationTitle("Review & Edit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveRecipe()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    private func saveRecipe() {
        let newRecipe = Recipe(
            name: name,
            ingredients: ingredients.filter { !$0.isEmpty },
            instructions: instructions.filter { !$0.isEmpty },
            cookingTime: cookingTime,
            servings: servings,
            difficulty: difficulty,
            tags: [],
            nutrition: NutritionInfo(calories: calories, protein: 0, carbs: 0, fat: 0, fiber: 0)
        )
        
        recipeStore.addRecipe(newRecipe)
        dismiss()
    }
}

// MARK: - Image Picker



// MARK: - Preview

#Preview {
    RecipeScannerView()
        .environment(RecipeStore())
}
