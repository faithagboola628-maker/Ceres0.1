//
//  MealPlanView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI

struct MealPlanView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @State private var showingAIGenerator = false
    @State private var showingManualPlanCreator = false
    @State private var currentWeekOffset = 0
    @State private var navigateToSearch = false
    
    // Get the active meal plan based on current week offset
    private var activeMealPlan: MealPlan? {
        let calendar = Calendar.current
        let targetWeekEnd = calendar.date(byAdding: .day, value: 6, to: currentWeekStart) ?? currentWeekStart
        
        // Find a plan that overlaps with the target week
        let coveringPlans = recipeStore.mealPlans.filter { plan in
            return (plan.startDate <= targetWeekEnd && plan.endDate >= currentWeekStart)
        }
        
        return coveringPlans.first
    }
    
    // Get the current week's start date based on offset
    private var currentWeekStart: Date {
        let calendar = Calendar.current
        let today = Date()
        
        // Get Sunday of the current week
        let weekday = calendar.component(.weekday, from: today)
        let daysFromSunday = weekday - 1 // Sunday is 1, so subtract 1
        let thisSunday = calendar.date(byAdding: .day, value: -daysFromSunday, to: today) ?? today
        let sundayStart = calendar.startOfDay(for: thisSunday)
        
        // Add weeks based on offset
        return calendar.date(byAdding: .weekOfYear, value: currentWeekOffset, to: sundayStart) ?? sundayStart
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
    }
    
    private var contentView: some View {
        ZStack {
            if recipeStore.mealPlans.isEmpty {
                emptyStateView
            } else if let plan = activeMealPlan {
                MealPlanScheduleView(
                    plan: plan,
                    currentWeekOffset: $currentWeekOffset,
                    onAddToGrocery: {
                        addAllIngredientsToGroceryList(plan: plan)
                    },
                    onSearchTap: {
                        navigateToSearch = true
                    }
                )
            } else {
                // Show empty week view when navigating to a week without a plan
                EmptyWeekView(
                    currentWeekOffset: $currentWeekOffset,
                    currentWeekStart: currentWeekStart,
                    onSearchTap: {
                        navigateToSearch = true
                    },
                    onCreatePlan: {
                        showingManualPlanCreator = true
                    }
                )
            }
            
            NavigationLink(destination: SearchView().environment(recipeStore), isActive: $navigateToSearch) {
                EmptyView()
            }
            .hidden()
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingAIGenerator) {
            AIMealPlanGeneratorView()
                .environment(recipeStore)
        }
        .sheet(isPresented: $showingManualPlanCreator) {
            ManualMealPlanView()
                .environment(recipeStore)
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 0) {
            TopSearchButton {
                navigateToSearch = true
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            
            Spacer()
            
            VStack(spacing: 20) {
                Image(systemName: "calendar.badge.plus")
                    .font(.system(size: 60))
                    .foregroundColor(AppColors.secondaryText)
                
                Text("No meal plans yet")
                    .font(AppFonts.title)
                    .foregroundColor(AppColors.text)
                
                Text("Create your first meal plan to organize your week")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                VStack(spacing: 12) {
                    Button(action: { showingManualPlanCreator = true }) {
                        HStack {
                            Image(systemName: "calendar")
                            Text("Create Manual Plan")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.primary)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    
                    Button(action: { showingAIGenerator = true }) {
                        HStack {
                            Image(systemName: "sparkles")
                            Text("Generate AI Plan")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.primary)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 40)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.white)
    }
    
    private func addAllIngredientsToGroceryList(plan: MealPlan) {
        var allIngredients: [String] = []
        
        for (_, dayMeals) in plan.meals {
            for (_, recipeOptional) in dayMeals {
                if let recipe = recipeOptional {
                    allIngredients.append(contentsOf: recipe.ingredients)
                }
            }
        }
        
        let uniqueIngredients = Array(Set(allIngredients))
        
        for ingredient in uniqueIngredients {
            let item = GroceryItem(
                name: ingredient,
                quantity: "",
                category: "From Meal Plan",
                isCompleted: false,
                estimatedPrice: nil
            )
            recipeStore.groceryItems.append(item)
        }
        
        recipeStore.saveGroceryList()
    }
}

// MARK: - Meal Plan Schedule View

struct MealPlanScheduleView: View {
    @Environment(RecipeStore.self) private var recipeStore
    let plan: MealPlan
    @Binding var currentWeekOffset: Int
    let onAddToGrocery: () -> Void
    let onSearchTap: () -> Void
    
    @State private var showingRecipeSelector = false
    @State private var selectedDate: Date?
    @State private var selectedMealType: String = ""
    
    private let mealOrder: [(key: String, title: String)] = [
        ("breakfast", "Breakfast"),
        ("lunch", "Lunch"),
        ("dinner", "Dinner")
    ]
    
    private var sortedDays: [(date: Date, title: String, meals: [String: Recipe?])] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        
        // Generate all 7 days of the week starting from Sunday
        var allDays: [(date: Date, title: String, meals: [String: Recipe?])] = []
        
        let dayTitleFormatter = DateFormatter()
        dayTitleFormatter.dateFormat = "EEEE"
        
        for dayOffset in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: currentWeekStart) {
                let dayKey = formatter.string(from: date)
                let dayTitle = dayTitleFormatter.string(from: date)
                
                // Get meals for this day from the plan, or use empty dictionary
                let meals = plan.meals[dayKey] ?? [:]
                
                allDays.append((date, dayTitle, meals))
            }
        }
        
        return allDays
    }
    
    private var currentWeekStart: Date {
        let calendar = Calendar.current
        let today = Date()
        
        // Get Sunday of the current week
        let weekday = calendar.component(.weekday, from: today)
        let daysFromSunday = weekday - 1 // Sunday is 1, so subtract 1
        let thisSunday = calendar.date(byAdding: .day, value: -daysFromSunday, to: today) ?? today
        let sundayStart = calendar.startOfDay(for: thisSunday)
        
        // Add weeks based on offset
        return calendar.date(byAdding: .weekOfYear, value: currentWeekOffset, to: sundayStart) ?? sundayStart
    }
    
    private var currentWeekEnd: Date {
        let calendar = Calendar.current
        return calendar.date(byAdding: .day, value: 6, to: currentWeekStart) ?? currentWeekStart
    }
    
    private var weekTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let start = formatter.string(from: currentWeekStart)
        let end = formatter.string(from: currentWeekEnd)
        return "\(start) - \(end)"
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerSection
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, AppSpacing.medium)
            
            ScrollView {
                listContent
            }
            .background(.white)
        }
        .background(.white)
        .sheet(isPresented: $showingRecipeSelector) {
            if let date = selectedDate {
                MealPlanRecipeSelectorView(
                    selectedDate: date,
                    mealType: selectedMealType,
                    plan: plan
                )
                .environment(recipeStore)
            }
        }
    }
    
    private var listContent: some View {
        VStack(alignment: .leading, spacing: AppSpacing.large) {
            ForEach(sortedDays, id: \.date) { day in
                VStack(alignment: .leading, spacing: AppSpacing.medium) {
                    Text(day.title)
                        .font(AppFonts.headline)
                        .foregroundColor(AppColors.secondaryText)
                        .padding(.horizontal, 20)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(mealOrder, id: \.key) { meal in
                                MealPlanMealCard(
                                    mealType: meal.title,
                                    recipe: day.meals[meal.key] ?? nil,
                                    onTap: {
                                        selectedDate = day.date
                                        selectedMealType = meal.key
                                        showingRecipeSelector = true
                                    },
                                    onRemove: day.meals[meal.key] != nil ? {
                                        removeRecipeFromPlan(date: day.date, mealType: meal.key)
                                    } : nil
                                )
                                .frame(width: 180)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
            
            addToGroceryButton
                .padding(.top, AppSpacing.small)
                .padding(.horizontal, 20)
        }
        .padding(.bottom, 32)
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Meal Plans")
                    .font(AppFonts.largeTitle)
                    .foregroundColor(AppColors.text)
                Spacer()
                Button(action: {}) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.title)
                        .foregroundColor(AppColors.primary)
                        .padding(8)
                        .background(AppColors.primary.opacity(0.15))
                        .clipShape(Circle())
                }
            }
            
            HStack(spacing: 20) {
                CircleButton(icon: "chevron.left", action: {
                    withAnimation {
                        currentWeekOffset -= 1
                    }
                })
                VStack(spacing: 4) {
                    Text(weekLabel)
                        .font(AppFonts.headline)
                        .foregroundColor(AppColors.text)
                    Text(weekTitle)
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
                CircleButton(icon: "chevron.right", action: {
                    withAnimation {
                        currentWeekOffset += 1
                    }
                })
                Spacer()
            }
        }
    }
    
    private var weekLabel: String {
        if currentWeekOffset == 0 {
            return "This Week"
        } else if currentWeekOffset == 1 {
            return "Next Week"
        } else if currentWeekOffset == -1 {
            return "Last Week"
        } else {
            return currentWeekOffset > 0 ? "\(currentWeekOffset) Weeks Ahead" : "\(abs(currentWeekOffset)) Weeks Ago"
        }
    }
    
    private var addToGroceryButton: some View {
        Button(action: onAddToGrocery) {
            HStack {
                Image(systemName: "cart.badge.plus")
                Text("Add All To Grocery List")
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(AppColors.primary)
            .cornerRadius(16)
        }
    }
    
    private func removeRecipeFromPlan(date: Date, mealType: String) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MMM d"
        let dayKey = dateFormatter.string(from: date)
        
        if let index = recipeStore.mealPlans.firstIndex(where: { $0.id == plan.id }) {
            var updatedPlan = recipeStore.mealPlans[index]
            
            // Remove the recipe by setting it to nil
            updatedPlan.meals[dayKey]?[mealType] = nil
            
            recipeStore.mealPlans[index] = updatedPlan
            recipeStore.saveMealPlanList()
        }
    }
}

// MARK: - Meal Plan Meal Card


// MARK: - Circle Button
private struct CircleButton: View {
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(AppFonts.headline)
                .foregroundColor(AppColors.primary)
                .frame(width: 36, height: 36)
                .background(AppColors.primary.opacity(0.15))
                .clipShape(Circle())
        }
    }
}

// MARK: - Empty Week View

struct EmptyWeekView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Binding var currentWeekOffset: Int
    let currentWeekStart: Date
    let onSearchTap: () -> Void
    let onCreatePlan: () -> Void
    
    @State private var showingRecipeSelector = false
    @State private var selectedDate: Date?
    @State private var selectedMealType: String = ""
    
    private let mealOrder: [(key: String, title: String)] = [
        ("breakfast", "Breakfast"),
        ("lunch", "Lunch"),
        ("dinner", "Dinner")
    ]
    
    private var currentWeekEnd: Date {
        let calendar = Calendar.current
        return calendar.date(byAdding: .day, value: 6, to: currentWeekStart) ?? currentWeekStart
    }
    
    private var weekTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let start = formatter.string(from: currentWeekStart)
        let end = formatter.string(from: currentWeekEnd)
        return "\(start) - \(end)"
    }
    
    private var weekLabel: String {
        if currentWeekOffset == 0 {
            return "This Week"
        } else if currentWeekOffset == 1 {
            return "Next Week"
        } else if currentWeekOffset == -1 {
            return "Last Week"
        } else {
            return currentWeekOffset > 0 ? "\(currentWeekOffset) Weeks Ahead" : "\(abs(currentWeekOffset)) Weeks Ago"
        }
    }
    
    private var weekDays: [(date: Date, title: String)] {
        let calendar = Calendar.current
        var days: [(Date, String)] = []
        
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "EEEE" // Full day name
        
        // Generate 7 days starting from Sunday
        for dayOffset in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: currentWeekStart) {
                let dayTitle = dayFormatter.string(from: date)
                days.append((date, dayTitle))
            }
        }
        
        return days
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerSection
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, AppSpacing.medium)
            
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.large) {
                    ForEach(weekDays, id: \.date) { day in
                        VStack(alignment: .leading, spacing: AppSpacing.medium) {
                            Text(day.title)
                                .font(AppFonts.headline)
                                .foregroundColor(AppColors.secondaryText)
                                .padding(.horizontal, 20)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(mealOrder, id: \.key) { meal in
                                        EmptyMealCard(
                                            mealType: meal.title,
                                            onTap: {
                                                selectedDate = day.date
                                                selectedMealType = meal.key
                                                showingRecipeSelector = true
                                            }
                                        )
                                        .frame(width: 180)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                    }
                    
                    createPlanButton
                        .padding(.top, AppSpacing.small)
                        .padding(.horizontal, 20)
                }
                .padding(.bottom, 32)
            }
        }
        .background(.white)
        .sheet(isPresented: $showingRecipeSelector) {
            if let date = selectedDate {
                EmptyWeekRecipeSelectorView(
                    selectedDate: date,
                    mealType: selectedMealType,
                    currentWeekStart: currentWeekStart,
                    currentWeekEnd: currentWeekEnd
                )
                .environment(recipeStore)
            }
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Meal Plans")
                    .font(AppFonts.largeTitle)
                    .foregroundColor(AppColors.text)
                Spacer()
                Button(action: {}) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.title)
                        .foregroundColor(AppColors.primary)
                        .padding(8)
                        .background(AppColors.primary.opacity(0.15))
                        .clipShape(Circle())
                }
            }
            
            HStack(spacing: 20) {
                CircleButton(icon: "chevron.left", action: {
                    withAnimation {
                        currentWeekOffset -= 1
                    }
                })
                VStack(spacing: 4) {
                    Text(weekLabel)
                        .font(AppFonts.headline)
                        .foregroundColor(AppColors.text)
                    Text(weekTitle)
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
                CircleButton(icon: "chevron.right", action: {
                    withAnimation {
                        currentWeekOffset += 1
                    }
                })
                Spacer()
            }
        }
    }
    
    private var createPlanButton: some View {
        Button(action: onCreatePlan) {
            HStack {
                Image(systemName: "calendar.badge.plus")
                Text("Create Plan for This Week")
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(AppColors.primary)
            .cornerRadius(16)
        }
    }
}

// MARK: - Empty Meal Card

struct EmptyMealCard: View {
    let mealType: String
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                Image(systemName: "plus.circle")
                    .font(.system(size: 32))
                    .foregroundColor(AppColors.primary.opacity(0.5))
                
                Text(mealType)
                    .font(AppFonts.headline)
                    .foregroundColor(AppColors.text)
                
                Text("Add Recipe")
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 140)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(AppColors.primary.opacity(0.3), lineWidth: 2)
                    .background(AppColors.secondaryBackground.opacity(0.3))
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Empty Week Recipe Selector

struct EmptyWeekRecipeSelectorView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    
    let selectedDate: Date
    let mealType: String
    let currentWeekStart: Date
    let currentWeekEnd: Date
    
    var body: some View {
        NavigationView {
            ScrollView {
                if recipeStore.recipes.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "book.closed")
                            .font(.system(size: 60))
                            .foregroundColor(AppColors.secondaryText)
                            .padding(.top, 60)
                        
                        Text("No recipes available")
                            .font(AppFonts.headline)
                            .foregroundColor(AppColors.text)
                        
                        Text("Add some recipes first to build your meal plan")
                            .font(AppFonts.body)
                            .foregroundColor(AppColors.secondaryText)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(recipeStore.recipes) { recipe in
                            RecipeListCard(recipe: recipe) {
                                addRecipeToNewPlan(recipe)
                            }
                        }
                    }
                    .padding()
                }
            }
            .background(AppColors.background)
            .navigationTitle("Select Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
    
    private func addRecipeToNewPlan(_ recipe: Recipe) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MMM d"
        let dayKey = dateFormatter.string(from: selectedDate)
        
        // Check if there's already a plan that covers this week
        let calendar = Calendar.current
        let existingPlan = recipeStore.mealPlans.first { plan in
            return (plan.startDate <= currentWeekEnd && plan.endDate >= currentWeekStart)
        }
        
        if let plan = existingPlan, let index = recipeStore.mealPlans.firstIndex(where: { $0.id == plan.id }) {
            // Update existing plan
            var updatedPlan = recipeStore.mealPlans[index]
            
            // Make sure the day exists in the meals dictionary
            if updatedPlan.meals[dayKey] == nil {
                updatedPlan.meals[dayKey] = [:]
            }
            
            // Add the recipe to the specific meal type
            updatedPlan.meals[dayKey]?[mealType] = recipe
            
            recipeStore.mealPlans[index] = updatedPlan
            recipeStore.saveMealPlanList()
        } else {
            // Create new plan for this week starting on Sunday
            var mealsWithDayNames: [String: [String: Recipe?]] = [:]
            
            // Generate all 7 days starting from Sunday (currentWeekStart)
            for dayOffset in 0..<7 {
                if let date = calendar.date(byAdding: .day, value: dayOffset, to: currentWeekStart) {
                    let dayName = dateFormatter.string(from: date)
                    mealsWithDayNames[dayName] = [:]
                }
            }
            
            // Add the selected recipe to the specific day and meal type
            mealsWithDayNames[dayKey]?[mealType] = recipe
            
            let newPlan = MealPlan(
                startDate: currentWeekStart,
                endDate: currentWeekEnd,
                meals: mealsWithDayNames,
                isAIGenerated: false
            )
            
            recipeStore.mealPlans.append(newPlan)
            recipeStore.saveMealPlanList()
        }
        
        dismiss()
    }
}

// MARK: - Recipe List Card

struct RecipeListCard: View {
    let recipe: Recipe
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Recipe Image
                if let imageName = recipe.imageURL, !imageName.isEmpty {
                    Image(imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 80, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AppColors.primary.opacity(0.1))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: "fork.knife")
                                .font(.title2)
                                .foregroundColor(AppColors.primary.opacity(0.5))
                        )
                }
                
                // Recipe Info
                VStack(alignment: .leading, spacing: 8) {
                    Text(recipe.name)
                        .font(AppFonts.headline)
                        .foregroundColor(AppColors.text)
                        .multilineTextAlignment(.leading)
                    
                    HStack(spacing: 12) {
                        Label("\(recipe.cookingTime) min", systemImage: "clock")
                            .font(AppFonts.caption)
                            .foregroundColor(AppColors.secondaryText)
                        
                        Label(recipe.difficulty.rawValue, systemImage: "chart.bar")
                            .font(AppFonts.caption)
                            .foregroundColor(AppColors.secondaryText)
                    }
                    
                    if !recipe.tags.isEmpty {
                        HStack(spacing: 6) {
                            ForEach(recipe.tags.prefix(2), id: \.self) { tag in
                                Text(tag)
                                    .font(AppFonts.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(AppColors.primary.opacity(0.1))
                                    .foregroundColor(AppColors.primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            .padding()
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Manual Meal Plan Creator

struct ManualMealPlanView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var planName = ""
    @State private var startDate = Calendar.current.startOfDay(for: Date())
    @State private var endDate = Calendar.current.date(byAdding: .day, value: 6, to: Calendar.current.startOfDay(for: Date())) ?? Calendar.current.startOfDay(for: Date())
    @State private var selectedDay = Calendar.current.startOfDay(for: Date())
    @State private var mealsByDay: [Date: [String: Recipe?]] = [:]
    @State private var showingRecipeSelector = false
    @State private var selectedMealType: String = "breakfast"
    
    private let calendar = Calendar.current
    private let maxRangeLength = 30
    
    var dateRange: [Date] {
        guard endDate >= startDate else { return [] }
        var dates: [Date] = []
        var current = startDate
        
        while current <= endDate {
            dates.append(current)
            if let next = calendar.date(byAdding: .day, value: 1, to: current) {
                current = next
            } else {
                break
            }
        }
        return dates
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: AppSpacing.large) {
                    planDetailsCard
                    
                    MiniCalendarRangePicker(
                        startDate: $startDate,
                        endDate: $endDate,
                        selectedDate: $selectedDay,
                        mealsByDay: mealsByDay,
                        maxSpanInDays: maxRangeLength
                    )
                    
                    selectedDaySection
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Create Meal Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveMealPlan()
                    }
                    .fontWeight(.semibold)
                    .disabled(planName.isEmpty || dateRange.isEmpty)
                }
            }
            .onAppear {
                selectedDay = startDate
            }
            .onChange(of: startDate) { _ in
                startDate = calendar.startOfDay(for: startDate)
                if let cappedEnd = calendar.date(byAdding: .day, value: maxRangeLength, to: startDate),
                   endDate > cappedEnd {
                    endDate = cappedEnd
                }
                if endDate < startDate {
                    endDate = startDate
                }
                clampSelectedDay()
                pruneMealsToCurrentRange()
            }
            .onChange(of: endDate) { _ in
                endDate = calendar.startOfDay(for: min(endDate, calendar.date(byAdding: .day, value: maxRangeLength, to: startDate) ?? endDate))
                if endDate < startDate {
                    endDate = startDate
                }
                clampSelectedDay()
                pruneMealsToCurrentRange()
            }
            .sheet(isPresented: $showingRecipeSelector) {
                RecipeSelectorView(selectedDay: selectedDay) { recipe in
                    addMeal(recipe, to: selectedDay, mealType: selectedMealType)
                }
                .environment(recipeStore)
            }
        }
    }
    
    private var planDetailsCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.medium) {
            TextField("Plan name (e.g., Week of Nov 18)", text: $planName)
                .textFieldStyle(.roundedBorder)
            
            Divider()
            
            HStack(spacing: AppSpacing.medium) {
                planDateColumn(title: "Start", date: startDate)
                planDateColumn(title: "End", date: endDate)
                Spacer()
                VStack(alignment: .leading) {
                    Text("\(dateRange.count) days")
                        .font(AppFonts.body)
                        .foregroundColor(AppColors.text)
                    Text("Max \(maxRangeLength) days")
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
            }
        }
        .padding()
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
    
    private var selectedDaySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Meals for \(Self.formatter.string(from: selectedDay))")
                .font(AppFonts.headline)
                .foregroundColor(AppColors.text)

            DayMealCard(
                date: selectedDay,
                breakfast: mealsByDay[selectedDay]?["breakfast"] ?? nil,
                lunch: mealsByDay[selectedDay]?["lunch"] ?? nil,
                dinner: mealsByDay[selectedDay]?["dinner"] ?? nil,
                onSelectMeal: { mealType in
                    selectedMealType = mealType
                    showingRecipeSelector = true
                },
                onRemoveMeal: { mealType in
                    removeMeal(from: selectedDay, mealType: mealType)
                }
            )
        }
    }

    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        return f
    }()
    
    private func planDateColumn(title: String, date: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(AppFonts.caption)
                .foregroundColor(AppColors.secondaryText)
            Text(date, style: .date)
                .font(AppFonts.body)
                .foregroundColor(AppColors.text)
        }
    }
    
    private func addMeal(_ recipe: Recipe, to date: Date, mealType: String) {
        let normalizedDate = calendar.startOfDay(for: date)
        if mealsByDay[normalizedDate] == nil {
            mealsByDay[normalizedDate] = [:]
        }
        mealsByDay[normalizedDate]?[mealType] = recipe
    }
    
    private func removeMeal(from date: Date, mealType: String) {
        let normalizedDate = calendar.startOfDay(for: date)
        mealsByDay[normalizedDate]?[mealType] = nil
    }
    
    private func saveMealPlan() {
        guard !dateRange.isEmpty else { return }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MMM d"
        
        var mealsWithDayNames: [String: [String: Recipe?]] = [:]
        for date in dateRange {
            let dayName = dateFormatter.string(from: date)
            let meals = mealsByDay[date] ?? [:]
            mealsWithDayNames[dayName] = meals
        }
        
        let newPlan = MealPlan(
            startDate: startDate,
            endDate: endDate,
            meals: mealsWithDayNames,
            isAIGenerated: false
        )
        
        recipeStore.mealPlans.append(newPlan)
        recipeStore.saveMealPlanList()
        dismiss()
    }
    
    private func clampSelectedDay() {
        if selectedDay < startDate {
            selectedDay = startDate
        } else if selectedDay > endDate {
            selectedDay = endDate
        }
        selectedDay = calendar.startOfDay(for: selectedDay)
    }
    
    private func pruneMealsToCurrentRange() {
        let validDates = Set(dateRange)
        mealsByDay = mealsByDay.filter { validDates.contains($0.key) }
        if !validDates.contains(selectedDay), let first = dateRange.first {
            selectedDay = first
        }
    }
}

// MARK: - Mini Calendar Range Picker

struct MiniCalendarRangePicker: View {
    @Binding var startDate: Date
    @Binding var endDate: Date
    @Binding var selectedDate: Date
    
    let mealsByDay: [Date: [String: Recipe?]]
    let maxSpanInDays: Int
    
    @State private var displayedMonth: Date
    @State private var isPickingRange = false
    @State private var pendingRangeStart: Date?
    
    private let calendar = Calendar.current
    private let weekdaySymbols = Calendar.current.shortWeekdaySymbols
    
    init(startDate: Binding<Date>, endDate: Binding<Date>, selectedDate: Binding<Date>, mealsByDay: [Date: [String: Recipe?]], maxSpanInDays: Int) {
        _startDate = startDate
        _endDate = endDate
        _selectedDate = selectedDate
        self.mealsByDay = mealsByDay
        self.maxSpanInDays = maxSpanInDays
        
        let cal = Calendar.current
        let month = cal.dateComponents([.year, .month], from: startDate.wrappedValue)
        _displayedMonth = State(initialValue: cal.date(from: month) ?? startDate.wrappedValue)
    }
    
    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: displayedMonth)
    }
    
    private var calendarDays: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth)) else {
            return []
        }
        
        let firstWeekday = calendar.component(.weekday, from: firstDay)
        let offset = (firstWeekday - calendar.firstWeekday + 7) % 7
        
        var days: [Date?] = Array(repeating: nil, count: offset)
        
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                days.append(date)
            }
        }
        
        while days.count % 7 != 0 {
            days.append(nil)
        }
        
        return days
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            weekdayHeader
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(calendarDays, id: \.self) { date in
                    MiniCalendarDayButton(
                        date: date,
                        isSelected: calendar.isDate(date ?? Date.distantPast, inSameDayAs: selectedDate),
                        isInRange: date.map { $0 >= startDate && $0 <= endDate } ?? false,
                        hasMeals: date.map { mealsByDay[calendar.startOfDay(for: $0)]?.values.contains(where: { $0 != nil }) ?? false } ?? false,
                        onTap: { tappedDate in
                            guard let tappedDate else { return }
                            handleSelection(for: tappedDate)
                        }
                    )
                }
            }
            
            Text(isPickingRange ? "Tap a start date, then choose the end of your plan (max \(maxSpanInDays) days)." : "Tap any highlighted day to add meals. Use Adjust Range to shift the schedule.")
                .font(AppFonts.caption)
                .foregroundColor(AppColors.secondaryText)
        }
        .padding()
        .background(AppColors.secondaryBackground.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onChange(of: startDate) { newValue in
            let month = calendar.dateComponents([.year, .month], from: newValue)
            if let firstOfMonth = calendar.date(from: month), firstOfMonth != displayedMonth {
                displayedMonth = firstOfMonth
            }
        }
        .onChange(of: selectedDate) { newValue in
            let month = calendar.dateComponents([.year, .month], from: newValue)
            if let firstOfMonth = calendar.date(from: month), firstOfMonth != displayedMonth {
                displayedMonth = firstOfMonth
            }
        }
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(monthTitle)
                        .font(AppFonts.headline)
                        .foregroundColor(AppColors.text)
                    Text("\(startDate, style: .date) - \(endDate, style: .date)")
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
                
                Spacer()
                
                HStack(spacing: 8) {
                    navButton(direction: -1, icon: "chevron.left")
                    navButton(direction: 1, icon: "chevron.right")
                }
            }
            
            Button(action: {
                isPickingRange.toggle()
                pendingRangeStart = nil
            }) {
                Label(isPickingRange ? "Finish Range" : "Adjust Range", systemImage: isPickingRange ? "checkmark.circle.fill" : "calendar.badge.plus")
                    .font(AppFonts.caption)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppColors.primary.opacity(0.15))
                    .clipShape(Capsule())
            }
        }
    }
    
    private var weekdayHeader: some View {
        HStack {
            ForEach(0..<weekdaySymbols.count, id: \.self) { index in
                let adjustedIndex = (index + calendar.firstWeekday - 1) % weekdaySymbols.count
                Text(weekdaySymbols[adjustedIndex].prefix(1))
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.secondaryText)
                    .frame(maxWidth: .infinity)
            }
        }
    }
    
    private func navButton(direction: Int, icon: String) -> some View {
        Button(action: {
            if let target = calendar.date(byAdding: .month, value: direction, to: displayedMonth) {
                displayedMonth = target
            }
        }) {
            Image(systemName: icon)
                .foregroundColor(AppColors.primary)
                .padding(6)
                .background(AppColors.primary.opacity(0.15))
                .clipShape(Circle())
        }
    }
    
    private func handleSelection(for date: Date) {
        let normalized = calendar.startOfDay(for: date)
        
        if isPickingRange {
            if pendingRangeStart == nil {
                pendingRangeStart = normalized
                startDate = normalized
                endDate = normalized
                selectedDate = normalized
            } else {
                applyRangeSelection(start: pendingRangeStart!, end: normalized)
                pendingRangeStart = nil
                isPickingRange = false
            }
        } else {
            guard normalized >= startDate && normalized <= endDate else { return }
            selectedDate = normalized
        }
    }
    
    private func applyRangeSelection(start: Date, end: Date) {
        let ordered = [start, end].sorted()
        var newStart = ordered.first!
        var newEnd = ordered.last!
        
        if let cappedEnd = calendar.date(byAdding: .day, value: maxSpanInDays - 1, to: newStart),
           newEnd > cappedEnd {
            newEnd = cappedEnd
        }
        
        startDate = newStart
        endDate = newEnd
        selectedDate = newStart
    }
}

private struct MiniCalendarDayButton: View {
    let date: Date?
    let isSelected: Bool
    let isInRange: Bool
    let hasMeals: Bool
    let onTap: (Date?) -> Void
    
    private var dayText: String {
        guard let date else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    var body: some View {
        Button {
            onTap(date)
        } label: {
            VStack(spacing: 4) {
                Text(dayText)
                    .font(AppFonts.body)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(6)
                    .foregroundColor(isSelected ? .white : (isInRange ? AppColors.text : AppColors.secondaryText))
                    .background(
                        Circle()
                            .fill(isSelected ? AppColors.primary : Color.clear)
                    )
                
                Circle()
                    .fill(AppColors.primary)
                    .frame(width: 5, height: 5)
                    .opacity(hasMeals ? 1 : 0)
            }
            .frame(height: 44)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isInRange ? AppColors.secondaryBackground.opacity(0.2) : Color.clear)
            )
        }
        .buttonStyle(.plain)
        .disabled(date == nil)
        .opacity(date == nil ? 0 : 1)
    }
}

// MARK: - Day Meal Card

struct DayMealCard: View {
    let date: Date
    let breakfast: Recipe?
    let lunch: Recipe?
    let dinner: Recipe?
    let onSelectMeal: (String) -> Void
    let onRemoveMeal: (String) -> Void
    
    var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }
    
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text(dayName)
                        .font(AppFonts.headline)
                        .foregroundColor(AppColors.text)
                    Text(dateString)
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
                Spacer()
            }
            
            MealRow(
                mealType: "Breakfast",
                recipe: breakfast,
                onSelect: { onSelectMeal("breakfast") },
                onRemove: { onRemoveMeal("breakfast") }
            )
            
            MealRow(
                mealType: "Lunch",
                recipe: lunch,
                onSelect: { onSelectMeal("lunch") },
                onRemove: { onRemoveMeal("lunch") }
            )
            
            MealRow(
                mealType: "Dinner",
                recipe: dinner,
                onSelect: { onSelectMeal("dinner") },
                onRemove: { onRemoveMeal("dinner") }
            )
        }
        .padding()
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Meal Row
struct MealRow: View {
    let mealType: String
    let recipe: Recipe?
    let onSelect: () -> Void
    let onRemove: () -> Void
    
    var body: some View {
        HStack {
            Text(mealType + ":")
                .font(AppFonts.body)
                .fontWeight(.medium)
                .frame(width: 80, alignment: .leading)
            
            if let recipe = recipe {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(recipe.name)
                            .font(AppFonts.body)
                        Text("\(recipe.cookingTime) min")
                            .font(AppFonts.caption)
                            .foregroundColor(AppColors.secondaryText)
                    }
                    
                    Spacer()
                    
                    Button(action: onRemove) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(AppColors.error)
                    }
                }
            } else {
                Button(action: onSelect) {
                    HStack {
                        Image(systemName: "plus.circle")
                            .font(AppFonts.caption)
                        Text("Add \(mealType)")
                            .font(AppFonts.caption)
                    }
                    .foregroundColor(AppColors.primary)
                }
                Spacer()
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Recipe Selector

struct RecipeSelectorView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    
    let selectedDay: Date
    let onSelectRecipe: (Recipe) -> Void
    
    var body: some View {
        NavigationView {
            List(recipeStore.recipes) { recipe in
                Button(action: {
                    onSelectRecipe(recipe)
                    dismiss()
                }) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(recipe.name)
                                .font(AppFonts.headline)
                            Text("\(recipe.cookingTime) min • \(recipe.difficulty.rawValue)")
                                .font(AppFonts.caption)
                                .foregroundColor(AppColors.secondaryText)
                        }
                        
                        Spacer()
                    }
                }
            }
            .navigationTitle("Select Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Meal Plan Recipe Selector

struct MealPlanRecipeSelectorView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    
    let selectedDate: Date
    let mealType: String
    let plan: MealPlan
    
    var body: some View {
        NavigationView {
            List(recipeStore.recipes) { recipe in
                Button(action: {
                    addRecipeToPlan(recipe)
                }) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(recipe.name)
                                .font(AppFonts.headline)
                                .foregroundColor(AppColors.text)
                            Text("\(recipe.cookingTime) min • \(recipe.difficulty.rawValue)")
                                .font(AppFonts.caption)
                                .foregroundColor(AppColors.secondaryText)
                        }
                        
                        Spacer()
                    }
                }
            }
            .navigationTitle("Select Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
    
    private func addRecipeToPlan(_ recipe: Recipe) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MMM d"
        let dayKey = dateFormatter.string(from: selectedDate)
        
        if let index = recipeStore.mealPlans.firstIndex(where: { $0.id == plan.id }) {
            var updatedPlan = recipeStore.mealPlans[index]
            
            if updatedPlan.meals[dayKey] == nil {
                updatedPlan.meals[dayKey] = [:]
            }
            updatedPlan.meals[dayKey]?[mealType] = recipe
            
            recipeStore.mealPlans[index] = updatedPlan
            recipeStore.saveMealPlanList()
        }
        
        dismiss()
    }
}

// MARK: - AI Meal Plan Generator

struct AIMealPlanGeneratorView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    @State private var days = 7
    @State private var selectedRestrictions: [DietaryRestriction] = []
    
    var body: some View {
        NavigationView {
            Form {
                Section("Plan Duration") {
                    Stepper("Days: \(days)", value: $days, in: 1...14)
                }
                
                Section("Dietary Restrictions") {
                    ForEach(DietaryRestriction.allCases, id: \.self) { restriction in
                        HStack {
                            Text(restriction.rawValue)
                            Spacer()
                            if selectedRestrictions.contains(restriction) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(AppColors.primary)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedRestrictions.contains(restriction) {
                                selectedRestrictions.removeAll { $0 == restriction }
                            } else {
                                selectedRestrictions.append(restriction)
                            }
                        }
                    }
                }
                
                Section {
                    Button("Generate Meal Plan") {
                        generatePlan()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("AI Meal Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
    
    private func generatePlan() {
        let newPlan = recipeStore.generateAIMealPlan(days: days, restrictions: selectedRestrictions)
        recipeStore.mealPlans.append(newPlan)
        recipeStore.saveMealPlanList()
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    MealPlanView()
        .environment(RecipeStore())
}
