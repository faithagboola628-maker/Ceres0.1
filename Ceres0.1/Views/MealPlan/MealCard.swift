//
//  MealCard.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 12/24/25.
//


//
//  MealCard.swift
//  Ceres0.1
//
//  Individual meal card component
//

import SwiftUI

struct MealCard: View {
    let title: String
    let meal: MealSlot?
    let mealType: MealType
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                // Meal type header
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 12)
                    .padding(.top, 12)
                
                if let meal = meal {
                    // Populated meal card
                    populatedCard(meal: meal)
                } else {
                    // Empty state
                    emptyCard
                }
            }
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Populated Card
    
    private func populatedCard(meal: MealSlot) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image
            ZStack(alignment: .bottom) {
                if let imageURL = meal.imageURL, let url = URL(string: imageURL) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        placeholderImage
                    }
                    .frame(width: 240, height: 180)
                    .clipped()
                } else {
                    placeholderImage
                        .frame(width: 240, height: 180)
                }
            }
            
            // Recipe info
            VStack(alignment: .leading, spacing: 4) {
                Text(meal.recipeName)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                HStack {
                    Text(meal.author)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("•")
                        .foregroundColor(.secondary)
                    
                    Text("\(meal.cookingTime) minutes")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(12)
            .frame(width: 240, alignment: .leading)
        }
    }
    
    // MARK: - Empty Card
    
    private var emptyCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 40))
                .foregroundColor(.orange.opacity(0.3))
            
            Text("Add \(title)")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(width: 240, height: 180)
        .background(Color(.systemGray6))
    }
    
    // MARK: - Placeholder Image
    
    private var placeholderImage: some View {
        ZStack {
            Color(.systemGray5)
            Image(systemName: "fork.knife")
                .font(.system(size: 40))
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Preview

#Preview {
    HStack {
        MealCard(
            title: "Breakfast",
            meal: MealSlot(
                recipeName: "Fluffy Pancakes",
                author: "Chef John",
                cookingTime: 15
            ),
            mealType: .breakfast,
            onTap: {}
        )
        
        MealCard(
            title: "Lunch",
            meal: nil,
            mealType: .lunch,
            onTap: {}
        )
    }
    .padding()
}