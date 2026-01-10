//
//  RecipeCard.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI

struct RecipeCard: View {
    let recipe: Recipe
    var width: CGFloat? = nil
    
    var body: some View {
        StyledRecipeCard(
            recipe: recipe,
            width: width,
            subtitle: "\(recipe.formattedCookTime) \(recipe.nutrition.calories) cal",
            showLikeBadge: true
        )
    }
}

// MARK: - Shared Styled Recipe Card

struct StyledRecipeCard: View {
    let recipe: Recipe
    var width: CGFloat? = 200
    var subtitle: String?
    var showLikeBadge: Bool = false
    
    private var imageSection: some View {
        Group {
            if let imageURL = recipe.imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    placeholderImage
                }
            } else {
                placeholderImage
            }
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(alignment: .topTrailing) {
            if showLikeBadge && recipe.isLiked {
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
                    .padding(8)
                    .background(Color.white.opacity(0.9))
                    .clipShape(Circle())
                    .padding(10)
            }
        }
    }
    
    private var placeholderImage: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.9, green: 0.9, blue: 0.9),
                Color(red: 0.82, green: 0.82, blue: 0.82)
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(
            Image(systemName: "photo")
                .font(.system(size: 36))
                .foregroundColor(.gray.opacity(0.8))
        )
    }
    
    var body: some View {
        let card = VStack(alignment: .leading, spacing: 12) {
            imageSection
            
            VStack(alignment: .leading, spacing: 6) {
                Text(recipe.name)
                    .font(.headline)
                    .foregroundColor(.black)
                    .lineLimit(2)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .lineLimit(2)
                }
            }
        }
        .padding(16)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
        
        if let width = width {
            card
                .frame(width: width, alignment: .leading)
        } else {
            card
        }
    }
}

// MARK: - Recipe Formatting Helpers

extension Recipe {
    var formattedCookTime: String {
        let hours = cookingTime / 60
        let minutes = cookingTime % 60
        if hours > 0 {
            return "\(hours) hr \(minutes) minutes"
        } else {
            return "\(minutes) minutes"
        }
    }
    
    var displayAuthorName: String {
        author?.username ?? "Author"
    }
}
