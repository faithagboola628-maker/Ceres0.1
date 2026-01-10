//
//  DayMealSection.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 12/24/25.
//


//
//  DayMealSection.swift
//  Ceres0.1
//
//  Day section with horizontal scrolling meal cards
//

import SwiftUI

struct DayMealSection: View {
    let day: DayMealPlan
    let dayIndex: Int
    let onMealTap: (MealType) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Day header
            Text(day.dayName)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
                .padding(.horizontal)
                .padding(.top, 16)
            
            // Meals scroll view
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    // Breakfast
                    MealCard(
                        title: "Breakfast",
                        meal: day.breakfast,
                        mealType: .breakfast,
                        onTap: { onMealTap(.breakfast) }
                    )
                    
                    // Lunch
                    MealCard(
                        title: "Lunch",
                        meal: day.lunch,
                        mealType: .lunch,
                        onTap: { onMealTap(.lunch) }
                    )
                    
                    // Dinner
                    MealCard(
                        title: "Dinner",
                        meal: day.dinner,
                        mealType: .dinner,
                        onTap: { onMealTap(.dinner) }
                    )
                    
                    // Snack (optional)
                    MealCard(
                        title: "Snack",
                        meal: day.snack,
                        mealType: .snack,
                        onTap: { onMealTap(.snack) }
                    )
                }
                .padding(.horizontal)
            }
            .padding(.bottom, 16)
        }
    }
}

// MARK: - Preview

#Preview {
    DayMealSection(
        day: DayMealPlan(
            date: Date(),
            breakfast: MealSlot(recipeName: "Pancakes", cookingTime: 15),
            lunch: MealSlot(recipeName: "Greek Salad", cookingTime: 10)
        ),
        dayIndex: 0,
        onMealTap: { _ in }
    )
}