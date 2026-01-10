//
//  MainTabView.swift
//  Ceres0.1
//
//  Main tab bar navigation for the app
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @Environment(RecipeStore.self) private var recipeStore


    var body: some View {
        ZStack(alignment: .bottom) {
            // Main content
            Group {
                switch selectedTab {
                case 0:
                    HomeView()
                        .environment(recipeStore)
                case 1:
                    InventoryView()
                        .environment(recipeStore)
                case 2:
                    MealPlanView()
                        .environment(recipeStore)
                case 3:
                    GroceryListView()
                        .environment(recipeStore)
                case 4:
                    ChatbotView()
                        .environment(recipeStore)
                default:
                    HomeView()
                        .environment(recipeStore)
                }
            }
            
            // Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}

// MARK: - Custom Tab Bar

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        HStack(spacing: 0) {
            TabBarButton(
                icon: "house.fill",
                title: "Home",
                isSelected: selectedTab == 0
            ) {
                selectedTab = 0
            }
            
            TabBarButton(
                icon: "archivebox.fill",
                title: "Inventory",
                isSelected: selectedTab == 1
            ) {
                selectedTab = 1
            }
            
            TabBarButton(
                icon: "calendar.badge.clock",
                title: "Meal Plan",
                isSelected: selectedTab == 2
            ) {
                selectedTab = 2
            }
            
            TabBarButton(
                icon: "cart.fill",
                title: "Grocery",
                isSelected: selectedTab == 3,
            ) {
                selectedTab = 3
            }
            
            TabBarButton(
                icon: "sparkles",
                title: "AI Assistent",
                isSelected: selectedTab == 4
            ) {
                selectedTab = 4
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 12)
        .padding(.bottom, 16)
        .background(
            .white
                .shadow(.drop(color: .black.opacity(0.1), radius: 10, y: -5))
        )
    }
}

// MARK: - Tab Bar Button

struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    var showBadge: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: isSelected ? icon : icon)
                        .font(.system(size: 24))
                        .foregroundColor(isSelected ? AppColors.primary : Color.gray)
                    
                    if showBadge {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 8, height: 8)
                            .offset(x: 4, y: -2)
                    }
                }
                .frame(height: 28)
                
                Text(title)
                    .font(.system(size: 11))
                    .foregroundColor(isSelected ? AppColors.primary : Color.gray)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - All Services View

struct AllServicesView: View {
    @Environment(RecipeStore.self) private var recipeStore

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    Text("All Services")
                        .font(AppFonts.largeTitle)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 20) {
                        ServiceCard(icon: "calendar", title: "Meal Plans", color: AppColors.primary)
                        ServiceCard(icon: "fork.knife", title: "Recipes", color: AppColors.secondaryBackground)
                        ServiceCard(icon: "cart", title: "Grocery", color: AppColors.titleText)
                        ServiceCard(icon: "refrigerator", title: "Inventory", color: AppColors.secondaryText)
                        ServiceCard(icon: "sparkles", title: "AI Chef", color: .purple)
                        ServiceCard(icon: "clock", title: "Quick Meals", color: .blue)
                        ServiceCard(icon: "heart.fill", title: "Favorites", color: .red)
                        ServiceCard(icon: "ellipsis", title: "More", color: .gray)
                    }
                    .padding(.horizontal)
                }
                .padding(.top, 20)
            }
            .background(Color(.systemGroupedBackground))
        }
    }
}

// MARK: - Service Card

struct ServiceCard: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(color)
                .frame(width: 70, height: 70)
                .background(color.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            
            Text(title)
                .font(AppFonts.caption)
                .foregroundColor(AppColors.text)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
    }
}

// MARK: - Profile View Placeholder

struct ProfileView: View {
    @Environment(RecipeStore.self) private var recipeStore

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    profileHeader
                    
                    statsSection
                    
                    menuSection
                    
                    Spacer()
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Profile")
        }
    }
    
    private var profileHeader: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(AppColors.primary)
            
            Text("Food Lover")
                .font(AppFonts.title)
                .foregroundColor(AppColors.text)
            
            Text("Cooking since 2024")
                .font(AppFonts.body)
                .foregroundColor(AppColors.secondaryText)
        }
        .padding(.top, 20)
    }
    
    private var statsSection: some View {
        HStack(spacing: 20) {
            StatCard(number: "\(recipeStore.recipes.count)", label: "Recipes")
            StatCard(number: "\(recipeStore.mealPlans.count)", label: "Meal Plans")
            StatCard(number: "\(recipeStore.savedRecipes.count)", label: "Saved")
        }
    }
    
    private var menuSection: some View {
        VStack(spacing: 12) {
            ProfileMenuItem(icon: "refrigerator", title: "My Inventory", color: AppColors.secondaryBackground) {
                // Navigate to inventory
            }
            
            ProfileMenuItem(icon: "star.fill", title: "Favorites", color: AppColors.titleText) {
                // Navigate to favorites
            }
            
            ProfileMenuItem(icon: "gearshape.fill", title: "Settings", color: AppColors.secondaryText) {
                // Navigate to settings
            }
            
            ProfileMenuItem(icon: "info.circle.fill", title: "About", color: .blue) {
                // Navigate to about
            }
        }
    }
}

// MARK: - Profile Menu Item

struct ProfileMenuItem: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 40)
                
                Text(title)
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.text)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            .padding()
            .background(.white)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let number: String
    let label: String
    
    var body: some View {
        VStack(spacing: 8) {
            Text(number)
                .font(AppFonts.title)
                .foregroundColor(AppColors.primary)
                .bold()
            
            Text(label)
                .font(AppFonts.caption)
                .foregroundColor(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.white)
        .cornerRadius(12)
    }
}

// MARK: - Preview

#Preview {
    MainTabView()
        .environment(RecipeStore())
}
