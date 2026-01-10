//
//  WebImporter.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 10/14/25.
//

import SwiftUI
import VisionKit
import Vision
import Foundation



class WebRecipeImporter: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func importRecipe(from urlString: String) async -> ParsedRecipeData? {
        /*
         async = the function works asynchonously, pauses at await checkpoints
         the point of the checkpoints it to let the rest of the app run even if theres an error
         */
        guard let url = URL(string: urlString) else { //checks if its a valid url
            await MainActor.run { //CHECKPOINT
                errorMessage = "Invalid URL" //if theres a error
            }
            return nil
        }
        
        await MainActor.run {//CHECKPOINT
            isLoading = true
            errorMessage = nil
        }
        
        do {
            var request = URLRequest(url: url)
            request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
            
            let (data, _) = try await URLSession.shared.data(for: request) //gets url data
            guard let html = String(data: data, encoding: .utf8) else { //converts it to utf8
                await MainActor.run {//CHECKPOINT
                    errorMessage = "Could not read website content" // if theres a error in that process
                    isLoading = false
                }
                return nil
            }
            
            // Trys all parsing methods in order of reliability
            var recipe: ParsedRecipeData?
            
            // 1. JSON-LD (most reliable)
            recipe = parseJSONLD(from: html)
            
            // 2. Microdata (Schema.org in HTML)
            if recipe == nil {
                recipe = parseMicrodata(from: html)
            }
            
            // 3. OpenGraph + structured HTML
            if recipe == nil {
                recipe = parseStructuredHTML(from: html)
            }
            
            await MainActor.run {//CHECKPOINT
                isLoading = false
            }
            
            if let recipe = recipe {
                return recipe
            }
            
            await MainActor.run {//CHECKPOINT
                errorMessage = "Could not extract recipe from this website. Try a different recipe site like AllRecipes, Food Network, or Bon Appétit."
            }
            return nil
            
        } catch {
            await MainActor.run {
                errorMessage = "Failed to load website: \(error.localizedDescription)"
                isLoading = false
            }
            return nil
        }
    }
    
    ///this function does json parsing, the first reliable method to get the recipe data. It returns the parsed recipe data in that data struct
    private func parseJSONLD(from html: String) -> ParsedRecipeData? {//takes in a string of html....
        // Find all JSON-LD blocks
        let pattern = "<script[^>]*type=[\"']application/ld\\+json[\"'][^>]*>(.*?)</script>"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators, .caseInsensitive]) else {
            return nil
        }
        
        let nsString = html as NSString
        let matches = regex.matches(in: html, range: NSRange(location: 0, length: nsString.length))
        
        for match in matches {
            if match.numberOfRanges > 1 {
                let jsonString = nsString.substring(with: match.range(at: 1))
                
                guard let jsonData = jsonString.data(using: .utf8) else { continue }
                
                // Try parsing as single object
                if let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
                   let recipe = extractRecipeFromJSON(json) {
                    return recipe
                }
                
                // Try parsing as array
                if let jsonArray = try? JSONSerialization.jsonObject(with: jsonData) as? [[String: Any]] {
                    for item in jsonArray {
                        if let recipe = extractRecipeFromJSON(item) {
                            return recipe
                        }
                    }
                }
                
                // Handle @graph structure (common pattern)
                if let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
                   let graph = json["@graph"] as? [[String: Any]] {
                    for item in graph {
                        if let recipe = extractRecipeFromJSON(item) {
                            return recipe
                        }
                    }
                }
            }
        }
        
        return nil
    }
    
    private func extractRecipeFromJSON(_ json: [String: Any]) -> ParsedRecipeData? {
        // Check if this is a Recipe type (handle both string and array)
        var isRecipe = false
        if let type = json["@type"] as? String {
            isRecipe = type.lowercased().contains("recipe")
        } else if let types = json["@type"] as? [String] {
            isRecipe = types.contains { $0.lowercased().contains("recipe") }
        }
        
        guard isRecipe else { return nil }
        
        let name = json["name"] as? String ?? json["headline"] as? String ?? "Imported Recipe"
        
        // Extract ingredients (handle multiple formats)
        var ingredients: [String] = []
        if let recipeIngredients = json["recipeIngredient"] as? [String] {
            ingredients = recipeIngredients
        } else if let recipeIngredients = json["ingredients"] as? [String] {
            ingredients = recipeIngredients
        } else if let recipeIngredients = json["recipeIngredient"] as? [Any] {
            ingredients = recipeIngredients.compactMap { $0 as? String }
        }
        
        // Extract instructions (handle multiple formats)
        var instructions: [String] = []
        if let recipeInstructions = json["recipeInstructions"] as? [Any] {
            for instruction in recipeInstructions {
                if let step = instruction as? String {
                    instructions.append(cleanText(step))
                } else if let stepDict = instruction as? [String: Any] {
                    if let text = stepDict["text"] as? String {
                        instructions.append(cleanText(text))
                    } else if let itemListElement = stepDict["itemListElement"] as? [[String: Any]] {
                        for item in itemListElement {
                            if let text = item["text"] as? String {
                                instructions.append(cleanText(text))
                            }
                        }
                    }
                }
            }
        } else if let recipeInstructions = json["recipeInstructions"] as? String {
            let steps = recipeInstructions.components(separatedBy: CharacterSet(charactersIn: ".!"))
                .map { cleanText($0) }
                .filter { $0.count > 10 }
            instructions = steps
        }
        
        // Extract timing
        var cookingTime: Int?
        if let totalTime = json["totalTime"] as? String {
            cookingTime = parseDuration(totalTime)
        }
        if cookingTime == nil, let cookTime = json["cookTime"] as? String {
            cookingTime = parseDuration(cookTime)
        }
        if cookingTime == nil, let prepTime = json["prepTime"] as? String {
            cookingTime = parseDuration(prepTime)
        }
        
        // Extract servings
        var servings: Int?
        if let recipeYield = json["recipeYield"] as? String {
            servings = extractNumber(from: recipeYield)
        } else if let recipeYield = json["recipeYield"] as? Int {
            servings = recipeYield
        } else if let recipeYield = json["recipeYield"] as? [String], let first = recipeYield.first {
            servings = extractNumber(from: first)
        }
        
        // Extract nutrition
        var nutrition = NutritionInfo(calories: 0, protein: 0, carbs: 0, fat: 0, fiber: 0)
        if let nutritionDict = json["nutrition"] as? [String: Any] {
            if let calories = nutritionDict["calories"] as? String {
                nutrition.calories = extractNumber(from: calories) ?? 0
            } else if let calories = nutritionDict["calories"] as? Int {
                nutrition.calories = calories
            }
            
            if let protein = nutritionDict["proteinContent"] as? String {
                nutrition.protein = Double(extractNumber(from: protein) ?? 0)
            }
            if let carbs = nutritionDict["carbohydrateContent"] as? String {
                nutrition.carbs = Double(extractNumber(from: carbs) ?? 0)
            }
            if let fat = nutritionDict["fatContent"] as? String {
                nutrition.fat = Double(extractNumber(from: fat) ?? 0)
            }
            if let fiber = nutritionDict["fiberContent"] as? String {
                nutrition.fiber = Double(extractNumber(from: fiber) ?? 0)
            }
        }
        
        // Extract category/tags
        var tags: [String] = []
        if let category = json["recipeCategory"] as? String {
            tags.append(category)
        } else if let categories = json["recipeCategory"] as? [String] {
            tags.append(contentsOf: categories)
        }
        if let cuisine = json["recipeCuisine"] as? String {
            tags.append(cuisine)
        } else if let cuisines = json["recipeCuisine"] as? [String] {
            tags.append(contentsOf: cuisines)
        }
        
        guard !ingredients.isEmpty || !instructions.isEmpty else {
            return nil
        }
        
        return ParsedRecipeData(
            name: cleanText(name),
            ingredients: ingredients.isEmpty ? ["No ingredients found - add manually"] : ingredients.map { cleanText($0) },
            instructions: instructions.isEmpty ? ["No instructions found - add manually"] : instructions,
            cookingTime: cookingTime,
            servings: servings,
            nutrition: nutrition.calories > 0 ? nutrition : nil,
            tags: tags
        )
    }
    
    // MARK: - Microdata Parsing
    
    private func parseMicrodata(from html: String) -> ParsedRecipeData? {
        // Look for itemscope itemtype="https://schema.org/Recipe"
        guard html.contains("schema.org/Recipe") else { return nil }
        
        var name: String?
        var ingredients: [String] = []
        var instructions: [String] = []
        
        // Extract name
        if let nameMatch = extractMicrodataProperty(from: html, property: "name") {
            name = nameMatch
        }
        
        // Extract ingredients
        let ingredientProperties = ["recipeIngredient", "ingredient"]
        for prop in ingredientProperties {
            let found = extractAllMicrodataProperties(from: html, property: prop)
            if !found.isEmpty {
                ingredients = found
                break
            }
        }
        
        // Extract instructions
        let instructionProperties = ["recipeInstructions", "instructions"]
        for prop in instructionProperties {
            let found = extractAllMicrodataProperties(from: html, property: prop)
            if !found.isEmpty {
                instructions = found
                break
            }
        }
        
        guard let recipeName = name, (!ingredients.isEmpty || !instructions.isEmpty) else {
            return nil
        }
        
        return ParsedRecipeData(
            name: cleanText(recipeName),
            ingredients: ingredients.map { cleanText($0) },
            instructions: instructions.map { cleanText($0) },
            cookingTime: nil,
            servings: nil,
            nutrition: nil,
            tags: []
        )
    }
    
    private func extractMicrodataProperty(from html: String, property: String) -> String? {
        let pattern = "itemprop=[\"']\(property)[\"'][^>]*>([^<]+)"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else {
            return nil
        }
        
        let nsString = html as NSString
        if let match = regex.firstMatch(in: html, range: NSRange(location: 0, length: nsString.length)),
           match.numberOfRanges > 1 {
            return nsString.substring(with: match.range(at: 1))
        }
        return nil
    }
    
    private func extractAllMicrodataProperties(from html: String, property: String) -> [String] {
        let pattern = "itemprop=[\"']\(property)[\"'][^>]*>([^<]+)"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else {
            return []
        }
        
        let nsString = html as NSString
        let matches = regex.matches(in: html, range: NSRange(location: 0, length: nsString.length))
        
        return matches.compactMap { match in
            match.numberOfRanges > 1 ? nsString.substring(with: match.range(at: 1)) : nil
        }
    }
    
    // MARK: - Structured HTML Parsing
    
    private func parseStructuredHTML(from html: String) -> ParsedRecipeData? {
        var name = extractHTMLTitle(from: html) ?? "Imported Recipe"
        var ingredients: [String] = []
        var instructions: [String] = []
        
        // Try multiple ingredient selectors
        let ingredientSelectors = [
            "ingredient-text", "ingredient", "recipe-ingredient",
            "ingredients-item", "ingredient-list", "ingredient__text",
            "mntl-structured-ingredients__list-item"
        ]
        
        for selector in ingredientSelectors {
            ingredients = findElementsByClass(in: html, className: selector)
            if !ingredients.isEmpty { break }
        }
        
        // Try multiple instruction selectors
        let instructionSelectors = [
            "instruction-text", "instruction", "recipe-instruction",
            "step", "directions", "recipe-directions", "direction__text",
            "mntl-sc-block-html", "recipe__step"
        ]
        
        for selector in instructionSelectors {
            instructions = findElementsByClass(in: html, className: selector)
            if !instructions.isEmpty { break }
        }
        
        // Clean up results
        ingredients = ingredients.map { cleanText($0) }.filter { $0.count > 2 }
        instructions = instructions.map { cleanText($0) }.filter { $0.count > 10 }
        
        guard !ingredients.isEmpty || !instructions.isEmpty else {
            return nil
        }
        
        return ParsedRecipeData(
            name: cleanText(name),
            ingredients: ingredients.isEmpty ? ["No ingredients found - add manually"] : ingredients,
            instructions: instructions.isEmpty ? ["No instructions found - add manually"] : instructions,
            cookingTime: nil,
            servings: nil,
            nutrition: nil,
            tags: []
        )
    }
    
    // MARK: - Helper Functions
    
    private func extractHTMLTitle(from html: String) -> String? {
        if let titleMatch = html.range(of: "<title>(.*?)</title>", options: .regularExpression) {
            let titleTag = String(html[titleMatch])
            return titleTag
                .replacingOccurrences(of: "<title>", with: "")
                .replacingOccurrences(of: "</title>", with: "")
                .components(separatedBy: CharacterSet(charactersIn: "|-")).first?
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return nil
    }
    
    private func findElementsByClass(in html: String, className: String) -> [String] {
        // More flexible pattern - handles multiple classes
        let pattern = "<[^>]*class=[\"'][^\"']*\\b\(className)\\b[^\"']*[\"'][^>]*>(.*?)</[^>]+>"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators, .caseInsensitive]) else {
            return []
        }
        
        let nsString = html as NSString
        let matches = regex.matches(in: html, range: NSRange(location: 0, length: nsString.length))
        
        return matches.compactMap { match in
            match.numberOfRanges > 1 ? stripHTMLTags(from: nsString.substring(with: match.range(at: 1))) : nil
        }.filter { !$0.isEmpty }
    }
    
    private func stripHTMLTags(from string: String) -> String {
        return string
            .replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&apos;", with: "'")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private func cleanText(_ text: String) -> String {
        return text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "\\n+", with: "\n", options: .regularExpression)
    }
    
    private func parseDuration(_ duration: String) -> Int? {
        var totalMinutes = 0
        
        // ISO 8601 format (PT1H30M)
        if duration.hasPrefix("PT") || duration.hasPrefix("P") {
            if let hoursMatch = duration.range(of: "(\\d+)H", options: .regularExpression) {
                let hoursStr = String(duration[hoursMatch]).replacingOccurrences(of: "H", with: "")
                totalMinutes += (Int(hoursStr) ?? 0) * 60
            }
            
            if let minutesMatch = duration.range(of: "(\\d+)M", options: .regularExpression) {
                let minutesStr = String(duration[minutesMatch]).replacingOccurrences(of: "M", with: "")
                totalMinutes += Int(minutesStr) ?? 0
            }
            
            return totalMinutes > 0 ? totalMinutes : nil
        }
        
        // Plain text format (1 hour 30 minutes, 45 mins, etc.)
        let cleaned = duration.lowercased()
        if let hours = extractNumber(from: cleaned, pattern: "(\\d+)\\s*h") {
            totalMinutes += hours * 60
        }
        if let minutes = extractNumber(from: cleaned, pattern: "(\\d+)\\s*m") {
            totalMinutes += minutes
        }
        
        return totalMinutes > 0 ? totalMinutes : nil
    }
    
    private func extractNumber(from string: String, pattern: String? = nil) -> Int? {
        if let pattern = pattern {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else {
                return nil
            }
            let nsString = string as NSString
            if let match = regex.firstMatch(in: string, range: NSRange(location: 0, length: nsString.length)),
               match.numberOfRanges > 1 {
                let numberStr = nsString.substring(with: match.range(at: 1))
                return Int(numberStr)
            }
            return nil
        }
        
        // Default: extract first number from string
        let numbers = string.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        return Int(numbers)
    }
}

// MARK: - Recipe Editor View

struct ImportedRecipeEditorView: View {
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
                    .onDelete(perform: deleteIngredient)
                    
                    Button(action: addIngredient) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Ingredient")
                        }
                    }
                }
                
                Section("Instructions") {
                    ForEach(instructions.indices, id: \.self) { index in
                        TextEditor(text: $instructions[index])
                            .frame(minHeight: 60)
                    }
                    .onDelete(perform: deleteInstruction)
                    
                    Button(action: addInstruction) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Step")
                        }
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
    
    private func addIngredient() {
        ingredients.append("")
    }
    
    private func deleteIngredient(at offsets: IndexSet) {
        ingredients.remove(atOffsets: offsets)
    }
    
    private func addInstruction() {
        instructions.append("")
    }
    
    private func deleteInstruction(at offsets: IndexSet) {
        instructions.remove(atOffsets: offsets)
    }
    
    private func saveRecipe() {
        let newRecipe = Recipe(
            name: name,
            ingredients: ingredients.filter { !$0.isEmpty },
            instructions: instructions.filter { !$0.isEmpty },
            cookingTime: cookingTime,
            servings: servings,
            difficulty: difficulty,
            tags: tags,
            nutrition: NutritionInfo(calories: calories, protein: 0, carbs: 0, fat: 0, fiber: 0)
        )
        
        recipeStore.addRecipe(newRecipe)
        dismiss()
    }
}

// MARK: - URL Import View

struct URLImportView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @StateObject private var importer = WebRecipeImporter()
    @Environment(\.dismiss) private var dismiss
    
    @State private var urlString = ""
    @State private var showingRecipeEditor = false
    @State private var parsedRecipe: ParsedRecipeData?
    
    let onBack: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            if importer.isLoading {
                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Importing recipe...")
                        .font(.headline)
                    Text("Extracting ingredients and instructions")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            } else {
                Image(systemName: "link.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.orange)
                
                Text("Import from URL")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Paste a recipe URL from cooking websites")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Recipe URL")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    TextField("https://www.allrecipes.com/...", text: $urlString)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)
                        .keyboardType(.URL)
                        .textContentType(.URL)
                }
                .padding(.horizontal)
                
                if let error = importer.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                        .multilineTextAlignment(.center)
                }
                
                Button(action: importRecipe) {
                    Text("Import Recipe")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(urlString.isEmpty ? Color.gray : Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .disabled(urlString.isEmpty || importer.isLoading)
                .padding(.horizontal)
                
                // Example websites
                VStack(alignment: .leading, spacing: 8) {
                    Text("✓ Works best with:")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("• AllRecipes.com")
                        Text("• FoodNetwork.com")
                        Text("• BonAppetit.com")
                        Text("• SeriousEats.com")
                        Text("• TheKitchn.com")
                        Text("• BBCGoodFood.com")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                
                Button("Back") {
                    onBack()
                }
                .foregroundColor(.secondary)
                
                Spacer()
            }
        }
        .padding()
        .sheet(isPresented: $showingRecipeEditor) {
            if let parsed = parsedRecipe {
                ImportedRecipeEditorView(parsedData: parsed)
            }
        }
    }
    
    private func importRecipe() {
        Task {
            if let recipe = await importer.importRecipe(from: urlString) {
                await MainActor.run {
                    parsedRecipe = recipe
                    showingRecipeEditor = true
                }
            }
        }
    }
}
