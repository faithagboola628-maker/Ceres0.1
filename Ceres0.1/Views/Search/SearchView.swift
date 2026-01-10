//
//  SearchView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI

struct SearchView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @StateObject private var geminiService = GeminiService()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.presentationMode) var presentationMode
    
    @State private var searchText: String = ""
    @State private var selectedFilters: Set<String> = []
    @State private var showingFilters: Bool = false
    @State private var aiSuggestions: String = ""
    @State private var isLoadingSuggestions = false
    @State private var showAISuggestions = false
    @FocusState private var isSearchFocused: Bool
    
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
    
    private var filteredRecipes: [Recipe] {
        var recipes = recipeStore.recipes
        
        // Filter by search text
        if !searchText.isEmpty {
            recipes = recipes.filter { recipe in
                recipe.name.localizedCaseInsensitiveContains(searchText) ||
                recipe.ingredients.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
            }
        }
        
        // Filter by selected filters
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
        VStack(spacing: 0) {
            // Custom Navigation Bar with Search
            VStack(spacing: AppSpacing.small) {
                // Top Bar with Cancel Button and Search Bar
                HStack(spacing: AppSpacing.medium) {
                    // Search Bar (matching HomeView style)
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(AppColors.secondaryText)
                            .font(.system(size: 18, weight: .medium))
                        
                        TextField("Search recipes, ingredients...", text: $searchText)
                            .font(AppFonts.body)
                            .foregroundColor(AppColors.text)
                            .focused($isSearchFocused)
                        
                        if !searchText.isEmpty {
                            Button(action: {
                                searchText = ""
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(AppColors.secondaryText)
                                    .font(.system(size: 18))
                            }
                        }
                    }
                    .padding(.horizontal, AppSpacing.medium)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 3)
                    
                    // Cancel Button
                    Button(action: {
                        isSearchFocused = false
                        dismiss()
                    }) {
                        Text("Cancel")
                            .font(AppFonts.body)
                            .foregroundColor(AppColors.primary)
                    }
                }
                .padding(.horizontal, AppSpacing.medium)
                .padding(.top, AppSpacing.small)
                
                // Filter Chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppSpacing.small) {
                        ForEach(availableFilters, id: \.self) { filter in
                            FilterChip(
                                title: filter,
                                isSelected: selectedFilters.contains(filter)
                            ) {
                                toggleFilter(filter)
                            }
                        }
                    }
                    .padding(.horizontal, AppSpacing.medium)
                }
                .frame(height: 44)
            }
            .background(Color(.systemBackground))
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
            
            // Results
            ScrollView {
                if filteredRecipes.isEmpty {
                    // Empty State
                    VStack(spacing: AppSpacing.large) {
                        Spacer()
                            .frame(height: 80)
                        
                        Image(systemName: searchText.isEmpty ? "magnifyingglass" : "questionmark.circle")
                            .font(.system(size: 70))
                            .foregroundColor(AppColors.secondaryText.opacity(0.5))
                        
                        Text(searchText.isEmpty ? "Start searching" : "No recipes found")
                            .font(AppFonts.title)
                            .foregroundColor(AppColors.text)
                        
                        Text(searchText.isEmpty ?
                            "Search for recipes by name, ingredients, or use filters" :
                            "Try adjusting your search or filters")
                            .font(AppFonts.body)
                            .foregroundColor(AppColors.secondaryText)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, AppSpacing.extraLarge)
                        
                        if !selectedFilters.isEmpty {
                            Button(action: {
                                withAnimation {
                                    selectedFilters.removeAll()
                                }
                            }) {
                                HStack {
                                    Image(systemName: "xmark.circle")
                                    Text("Clear Filters")
                                }
                                .font(AppFonts.headline)
                                .foregroundColor(AppColors.primary)
                                .padding(.horizontal, AppSpacing.large)
                                .padding(.vertical, AppSpacing.medium)
                                .background(AppColors.primary.opacity(0.1))
                                .cornerRadius(12)
                            }
                        }
                        
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    LazyVStack(spacing: AppSpacing.medium) {
                        // Results Count
                        HStack {
                            Text("\(filteredRecipes.count) recipe\(filteredRecipes.count == 1 ? "" : "s") found")
                                .font(AppFonts.callout)
                                .foregroundColor(AppColors.secondaryText)
                            Spacer()
                        }
                        .padding(.horizontal, AppSpacing.medium)
                        .padding(.top, AppSpacing.medium)
                        
                        // Recipe Grid
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: AppSpacing.medium),
                            GridItem(.flexible(), spacing: AppSpacing.medium)
                        ], spacing: AppSpacing.medium) {
                            ForEach(filteredRecipes) { recipe in
                                NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                                    SearchRecipeCard(recipe: recipe)
                                }
                            }
                        }
                        .padding(.horizontal, AppSpacing.medium)
                        .padding(.bottom, AppSpacing.extraLarge)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .interactiveDismissDisabled(false)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                isSearchFocused = true
            }
        }
    }
    
    private func toggleFilter(_ filter: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if selectedFilters.contains(filter) {
                selectedFilters.remove(filter)
            } else {
                selectedFilters.insert(filter)
            }
        }
    }
}

// MARK: - Search Recipe Card

struct SearchRecipeCard: View {
    let recipe: Recipe
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Recipe Image
            ZStack(alignment: .topTrailing) {
                if let imageURL = recipe.imageURL, !imageURL.isEmpty {
                    AsyncImage(url: URL(string: imageURL)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color(.systemGray5))
                            .overlay(
                                Image(systemName: "fork.knife")
                                    .font(.system(size: 30))
                                    .foregroundColor(.gray)
                            )
                    }
                    .frame(height: 140)
                    .clipped()
                } else {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    AppColors.primary.opacity(0.3),
                                    AppColors.primary.opacity(0.1)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 140)
                        .overlay(
                            Image(systemName: "fork.knife")
                                .font(.system(size: 30))
                                .foregroundColor(AppColors.primary.opacity(0.6))
                        )
                }
                
                // Like Badge
                if recipe.isLiked {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Color.red)
                        .clipShape(Circle())
                        .padding(8)
                }
            }
            
            // Recipe Info
            VStack(alignment: .leading, spacing: 6) {
                Text(recipe.name)
                    .font(AppFonts.headline)
                    .foregroundColor(AppColors.text)
                    .lineLimit(2)
                    .frame(height: 44, alignment: .top)
                
                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 11))
                        Text("\(recipe.cookingTime)m")
                            .font(AppFonts.caption)
                    }
                    
                    HStack(spacing: 4) {
                        Image(systemName: "person.2")
                            .font(.system(size: 11))
                        Text("\(recipe.servings)")
                            .font(AppFonts.caption)
                    }
                }
                .foregroundColor(AppColors.secondaryText)
            }
            .padding(AppSpacing.small)
        }
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    NavigationView {
        SearchView()
            .environment(RecipeStore())
    }
}
