//
//  ContentView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI
//import CoreData
struct ContentView: View {
    @Bindable private var recipeStore = RecipeStore()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                    Text("Home")
                }
                .tag(0)

            
            MealPlanView()
                .tabItem {
                    Image(systemName: selectedTab == 2 ? "calendar.badge.clock" : "calendar")
                    Text("Meal Plan")
                }
                .tag(1)
            
            GroceryListView()
                .tabItem {
                    Image(systemName: selectedTab == 3 ? "cart.fill" : "cart")
                    Text("Grocery")
                }
                .tag(2)
            

            
            InventoryView()
                .tabItem {
                    Image(systemName: selectedTab == 5 ? "archivebox.fill" : "archivebox")
                    Text("Inventory")
                }
                .tag(4)
            
            FriendsView()
                .tabItem {
                    Image(systemName: selectedTab == 6 ? "person.2.fill" : "person.2")
                    Text("Friends")
                }
                .tag(5)
            ChatbotView()
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                    Text("AI Assistaint")
                }
                .tag(6)

        }
        .accentColor(.black)
        .onAppear {
            setupTabBarAppearance()
        }
        .environment(recipeStore)
    }
    
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white
        
        // Normal state
        appearance.stackedLayoutAppearance.normal.iconColor = .gray
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.gray,
            .font: UIFont.systemFont(ofSize: 10, weight: .medium)
        ]
        
        // Selected state
        appearance.stackedLayoutAppearance.selected.iconColor = .black
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor.black,
            .font: UIFont.systemFont(ofSize: 10, weight: .semibold)
        ]
        
        // Add shadow
        appearance.shadowColor = UIColor.black.withAlphaComponent(0.1)
        appearance.shadowImage = UIImage()
        
        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}
#Preview {
    ContentView()
}
