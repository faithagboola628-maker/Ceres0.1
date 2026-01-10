//
//  HomeView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI
import Foundation
import VisionKit
import Vision

struct HomeView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @StateObject private var mealPlanViewModel = MealPlanViewModel()
    @State private var showingAddRecipe = false
    @State private var showingScanner = false
    @State private var showingImagePicker = false
    @State private var showingURLImport = false
    @State private var scannedImage: UIImage?
    @State private var showingAssistaint = false
    @State private var showingAddMenu = false
    @State private var navigateToMealPlan = false
    @State private var showingSearch = false
    @State private var searchText = ""
    @State private var selectedFilters: Set<String> = []
    
    let availableFilters = [
        // Meal Types
        "Breakfast",
        "Lunch",
        "Dinner",
        "Snacks",
        "Desserts",
        "Appetizers",
        "Side Dishes",
        
        // Dietary
        "Vegetarian",
        "Vegan",
        "Gluten-Free",
        "Dairy-Free",
        "Keto",
        "Paleo",
        "Low-Carb",
        "High-Protein",
        
        // Cuisine
        "Italian",
        "Mexican",
        "Chinese",
        "Japanese",
        "Indian",
        "Thai",
        "Mediterranean",
        "American",
        "French",
        
        // Characteristics
        "Quick",
        "Easy",
        "Healthy",
        "Comfort Food",
        "Spicy",
        "Kid-Friendly",
        "One-Pot",
        "Slow Cooker",
        "Instant Pot",
        "Air Fryer",
        "No-Cook",
        "Baking"
    ]
    
    // MARK: - Helpers: Current Meal Slot
    
    private func currentMealSlot() -> (mealType: MealType, displayName: String)? {
        let now = Date()
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: now)
        let minute = calendar.component(.minute, from: now)
        let totalMinutes = hour * 60 + minute
        
        // Breakfast: 5am - 10:30am (300 minutes to 630 minutes)
        if totalMinutes >= 300 && totalMinutes < 630 {
            return (.breakfast, "Breakfast")
        }
        // Lunch: 10:30am - 3pm (630 minutes to 900 minutes)
        if totalMinutes >= 630 && totalMinutes < 900 {
            return (.lunch, "Lunch")
        }
        // Dinner: 3pm - 10pm (900 minutes to 1320 minutes)
        if totalMinutes >= 900 && totalMinutes < 1320 {
            return (.dinner, "Dinner")
        }
        return nil
    }
    
    private var todaysMeal: Recipe? {
        guard let plan = mealPlanViewModel.currentMealPlan else {
            return nil
        }
        
        let calendar = Calendar.current
        let today = Date()
        
        // Format today's date to match the meal plan keys
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MMM d"
        let todayKey = dateFormatter.string(from: today)
        
        // Get today's meals
        guard let todayMeals = plan.meals[todayKey] else {
            return nil
        }
        
        // Determine current meal slot based on time of day
        let hour = calendar.component(.hour, from: today)
        let mealType: String
        
        if hour < 11 {
            mealType = "breakfast"
        } else if hour < 16 {
            mealType = "lunch"
        } else {
            mealType = "dinner"
        }
        
        return todayMeals[mealType] ?? nil
    }
    
    private var heroRecipe: (recipe: Recipe?, mealName: String, mealType: String)? {
        guard let meal = todaysMeal else {
            // No meal planned - determine meal type by time
            let calendar = Calendar.current
            let hour = calendar.component(.hour, from: Date())
            let mealType: String
            
            if hour < 11 {
                mealType = "Breakfast"
            } else if hour < 16 {
                mealType = "Lunch"
            } else {
                mealType = "Dinner"
            }
            
            return (nil, "No meal planned", mealType)
        }
        
        // Determine meal type by time
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: Date())
        let mealType: String
        
        if hour < 11 {
            mealType = "Breakfast"
        } else if hour < 16 {
            mealType = "Lunch"
        } else {
            mealType = "Dinner"
        }
        
        // Meal is already a Recipe, so return it directly
        return (meal, meal.name, mealType)
    }
    private var suggestedRecipes: [Recipe] {
        // Get recipes based on inventory if available
        let inventoryBased = recipeStore.getRecipeSuggestionsFromInventory()
        if !inventoryBased.isEmpty {
            return Array(inventoryBased.prefix(10))
        }
        return Array(recipeStore.recipes.shuffled().prefix(10))
    }
    
    private var popularRecipes: [Recipe] {
        recipeStore.recipes.sorted { $0.isLiked && !$1.isLiked }
            + recipeStore.recipes.filter { !$0.isLiked }
    }
    
    var filteredRecipes: [Recipe] {
        var recipes = recipeStore.recipes
        
        // Filter by search text
        if !searchText.isEmpty {
            recipes = recipes.filter { recipe in
                recipe.name.localizedCaseInsensitiveContains(searchText) ||
                recipe.ingredients.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
            }
        }
        
        // Filter by selected filters (must have ALL selected tags)
        if !selectedFilters.isEmpty {
            recipes = recipes.filter { recipe in
                selectedFilters.allSatisfy { filter in
                    recipe.tags.contains(filter)
                }
            }
        }
        
        return recipes
    }
    
    var body: some View {
        Group {
            if #available(iOS 16.0, *) {
                NavigationStack {
                    contentView
                }
            } else {
                NavigationView {
                    contentView
                }
                .navigationViewStyle(.stack)
            }
        }
        .onAppear {
            mealPlanViewModel.loadMealPlans()
        }
    }
    
    private var contentView: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Search Button (same as GroceryView)
                    TopSearchButton {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            showingSearch = true
                        }
                    }
                    .padding(.horizontal, AppSpacing.medium)
                    .padding(.top, AppSpacing.small)
                    
                    // Primary Headline
                    Text(greetingText)
                        .font(.system(size: 42, weight: .heavy, design: .default))
                        .foregroundColor(.black)
                        .padding(.horizontal)
                        .padding(.top, 20)
                    
                    // Hero Card
                    if let hero = heroRecipe {
                        HeroMealCard(
                            recipe: hero.recipe,
                            mealName: hero.mealName,
                            mealType: hero.mealType
                        )
                        .padding(.horizontal)
                        .padding(.top, 16)
                    } else {
                        // Fallback hero card when no meal slot
                        HeroMealCard(
                            recipe: nil,
                            mealName: "No meal planned",
                            mealType: "Breakfast"
                        )
                        .padding(.horizontal)
                        .padding(.top, 16)
                    }
                    
                    // Suggested For You Section
                    if !recipeStore.recipes.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Suggested For You")
                                .font(.system(size: 24, weight: .bold, design: .default))
                                .foregroundColor(.black)
                                .padding(.horizontal)
                                .padding(.top, 24)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 15) {
                                    ForEach(suggestedRecipes) { recipe in
                                        NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                                            HomeRecipeCard(recipe: recipe)
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    // Popular Section
                    if !recipeStore.recipes.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Popular")
                                .font(.system(size: 24, weight: .bold, design: .default))
                                .foregroundColor(.black)
                                .padding(.horizontal)
                                .padding(.top, 24)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 15) {
                                    ForEach(Array(popularRecipes.prefix(10))) { recipe in
                                        NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                                            HomeRecipeCard(recipe: recipe)
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding(.bottom, 140) // Extra padding for tab bar and FAB
                    }
                }
            }
            .background(Color(.systemGray6))
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAddRecipe) {
                AddRecipeView()
            }
            .sheet(isPresented: $showingScanner) {
                ImagePicker(sourceType: .camera, selectedImage: $scannedImage)
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(sourceType: .photoLibrary, selectedImage: $scannedImage)
            }
            .sheet(isPresented: $showingURLImport) {
                NavigationView {
                    URLImportView(onBack: { showingURLImport = false })
                        .environment(recipeStore)
                }
            }
            .sheet(isPresented: $showingAssistaint) {
                ChatbotView()
            }
            
            // Full Screen Search Sheet
            if showingSearch {
                Color.clear
                    .sheet(isPresented: $showingSearch) {
                        SearchView()
                            .environment(recipeStore)
                    }
            }
            
            // Enhanced Floating Add Button
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    showingAddMenu = true
                }
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 64, height: 64)
                    .background(
                        ZStack {
                            // Gradient background using your custom colors
                            LinearGradient(
                                gradient: Gradient(colors: [AppColors.primary, AppColors.primary.opacity(0.8)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            
                            // Subtle inner shadow effect
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                .blur(radius: 1)
                        }
                    )
                    .clipShape(Circle())
                    .shadow(color: AppColors.primary.opacity(0.4), radius: 8, x: 0, y: 4)
                    .shadow(color: .black.opacity(0.15), radius: 12, x: 0, y: 6)
                    .overlay(
                        Circle()
                            .stroke(AppColors.primary.opacity(0.5), lineWidth: 1)
                            .blur(radius: 2)
                            .offset(x: 0, y: 2)
                    )
            }
            .padding(.trailing, AppSpacing.large)
            .padding(.bottom, AppSpacing.large)
            .padding(.bottom, AppSpacing.large)
            .padding(.bottom, AppSpacing.large)
            .padding(.bottom, AppSpacing.large)

            
            // Popup Overlay
            if showingAddMenu {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            showingAddMenu = false
                        }
                    }
                
                VStack {
                    Spacer()
                    
                    CustomActionMenu(
                        isPresented: $showingAddMenu,
                        onMakeRecipe: { showingAddRecipe = true },
                        onScanRecipe: { showingScanner = true },
                        onChoosePhoto: { showingImagePicker = true },
                        onImportURL: { showingURLImport = true }
                    )
                    .padding(.bottom, 100) // Add padding to clear the bottom tab bar
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .ignoresSafeArea()
            }
        }
        .background(
            NavigationLink(destination: MealPlanView().environment(recipeStore), isActive: $navigateToMealPlan) {
                EmptyView()
            }
                .hidden()
        )
    }
    
    // MARK: - Greeting Text
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let greeting: String
        
        if hour < 12 {
            greeting = "Good Morning"
        } else if hour < 17 {
            greeting = "Good Afternoon"
        } else {
            greeting = "Good Evening"
        }
        
        return "\(greeting), Faith!"
    }
}
// MARK: - Custom Action Menu

struct CustomActionMenu: View {
    @Binding var isPresented: Bool
    let onMakeRecipe: () -> Void
    let onScanRecipe: () -> Void
    let onChoosePhoto: () -> Void
    let onImportURL: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: AppSpacing.small) {
                // Drag indicator
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 40, height: 5)
                    .padding(.top, AppSpacing.small)
                
                Text("Create")
                    .font(AppFonts.title)
                    .foregroundColor(AppColors.text)
                    .padding(.top, AppSpacing.small)
                
                Text("What would you like to create?")
                    .font(AppFonts.callout)
                    .foregroundColor(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppSpacing.large)
            }
            .padding(.bottom, AppSpacing.medium)
            
            // Action Buttons
            VStack(spacing: AppSpacing.small) {
                // Make Recipe Button
                MenuActionButton(
                    icon: "pencil",
                    iconColor: AppColors.primary,
                    title: "Make Recipe",
                    subtitle: "Create a new recipe from scratch"
                ) {
                    dismissAndExecute(onMakeRecipe)
                }
                
                // Scan Recipe Button
                MenuActionButton(
                    icon: "camera.fill",
                    iconColor: AppColors.primary,
                    title: "Scan Recipe",
                    subtitle: "Take a photo of a recipe card"
                ) {
                    dismissAndExecute(onScanRecipe)
                }
                
                // Choose Photo Button
                MenuActionButton(
                    icon: "photo.fill",
                    iconColor: AppColors.primary,
                    title: "Choose Photo",
                    subtitle: "Select from your photo library"
                ) {
                    dismissAndExecute(onChoosePhoto)
                }
                
                // Import URL Button
                MenuActionButton(
                    icon: "link",
                    iconColor: AppColors.primary,
                    title: "Import from URL",
                    subtitle: "Paste a recipe website link"
                ) {
                    dismissAndExecute(onImportURL)
                }
            }
            .padding(.horizontal, AppSpacing.medium)
            
            // Cancel Button
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isPresented = false
                }
            }) {
                Text("Cancel")
                    .font(AppFonts.headline)
                    .foregroundColor(AppColors.secondaryText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
            }
            .padding(.horizontal, AppSpacing.medium)
            .padding(.top, AppSpacing.medium)
            .padding(.bottom, AppSpacing.large)
        }
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: -5)
    }
    
    private func dismissAndExecute(_ action: @escaping () -> Void) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            isPresented = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            action()
        }
    }
}

// MARK: - Menu Action Button

struct MenuActionButton: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.medium) {
                ZStack {
                    Circle()
                        .fill(iconColor.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(AppFonts.headline)
                        .foregroundColor(AppColors.text)
                    
                    Text(subtitle)
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color.gray.opacity(0.5))
            }
            .padding(AppSpacing.medium)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        }
    }
}

// MARK: - Hero Meal Card

struct HeroMealCard: View {
    let recipe: Recipe?
    let mealName: String
    let mealType: String
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Hero Image
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.98, green: 0.88, blue: 0.70),
                            Color(red: 0.92, green: 0.78, blue: 0.58)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 280)
                .overlay(
                    Group {
                        if let recipe = recipe, let imageURL = recipe.imageURL, !imageURL.isEmpty {
                            AsyncImage(url: URL(string: imageURL)) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Image(systemName: "photo")
                                    .font(.system(size: 80))
                                    .foregroundColor(.white.opacity(0.3))
                            }
                            .frame(height: 280)
                            .clipped()
                        } else {
                            Image(systemName: "fork.knife.circle.fill")
                                .font(.system(size: 120))
                                .foregroundColor(.white.opacity(0.3))
                                .offset(x: 100, y: -20)
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
            
            // Text Overlay
            VStack(alignment: .leading, spacing: 4) {
                Text("\(mealType):")
                    .font(.system(size: 16, weight: .medium, design: .default))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.6), radius: 3, x: 0, y: 1)
                
                Text(mealName)
                    .font(.system(size: 36, weight: .bold, design: .default))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.6), radius: 4, x: 0, y: 2)
                    .lineLimit(2)
            }
            .padding(.leading, 24)
            .padding(.bottom, 24)
        }
    }
}

// MARK: - Home Recipe Card

struct HomeRecipeCard: View {
    let recipe: Recipe

    var body: some View {
        StyledRecipeCard(
            recipe: recipe,
            width: 200,
            subtitle: "\(recipe.displayAuthorName) • \(recipe.formattedCookTime)",
            showLikeBadge: true
        )
    }
}

#Preview {
    HomeView()
        .environment(RecipeStore())
}
