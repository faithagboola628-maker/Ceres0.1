import SwiftUI
import Foundation

struct MealPlanMealCard: View {
    let mealType: String
    let recipe: Recipe?
    let onTap: () -> Void
    let onRemove: (() -> Void)?
    
    init(mealType: String, recipe: Recipe?, onTap: @escaping () -> Void, onRemove: (() -> Void)? = nil) {
        self.mealType = mealType
        self.recipe = recipe
        self.onTap = onTap
        self.onRemove = onRemove
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(mealType)
                .font(AppFonts.caption)
                .fontWeight(.semibold)
                .foregroundColor(AppColors.secondaryText)
            
            if let recipe = recipe {
                ZStack(alignment: .topTrailing) {
                    NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                        recipeCardContent(recipe: recipe)
                    }
                    .buttonStyle(.plain)
                    
                    // Remove button
                    if let onRemove = onRemove {
                        Button(action: onRemove) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title3)
                                .foregroundColor(.white)
                                .background(
                                    Circle()
                                        .fill(AppColors.error)
                                        .frame(width: 24, height: 24)
                                )
                        }
                        .padding(8)
                    }
                }
            } else {
                Button(action: onTap) {
                    placeholderCard
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    @ViewBuilder
    private func recipeCardContent(recipe: Recipe) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            // Recipe Image
            if let imageURL = recipe.imageURL, !imageURL.isEmpty {
                AsyncImage(url: URL(string: imageURL)) { phase in
                    switch phase {
                    case .empty:
                        RoundedRectangle(cornerRadius: 18)
                            .fill(AppColors.background.opacity(0.3))
                            .frame(height: 150)
                            .overlay(
                                ProgressView()
                            )
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 150)
                            .clipped()
                            .cornerRadius(18)
                    case .failure:
                        RoundedRectangle(cornerRadius: 18)
                            .fill(AppColors.background.opacity(0.3))
                            .frame(height: 150)
                            .overlay(
                                Image(systemName: "fork.knife")
                                    .font(.system(size: 40))
                                    .foregroundColor(AppColors.secondaryText.opacity(0.5))
                            )
                    @unknown default:
                        EmptyView()
                    }
                }
            } else {
                RoundedRectangle(cornerRadius: 18)
                    .fill(AppColors.background.opacity(0.3))
                    .frame(height: 150)
                    .overlay(
                        Image(systemName: "fork.knife")
                            .font(.system(size: 40))
                            .foregroundColor(AppColors.secondaryText.opacity(0.5))
                    )
            }
            
            // Recipe Info
            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.name)
                    .font(AppFonts.headline)
                    .foregroundColor(AppColors.text)
                    .lineLimit(2)
                
                Text("\(recipe.author?.username ?? "Author") • \(recipe.cookingTime) min")
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
    }
    
    private var placeholderCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [6]))
                .foregroundColor(AppColors.secondaryText.opacity(0.3))
                .frame(height: 150)
                .overlay(
                    Image(systemName: "plus.circle")
                        .font(.system(size: 36))
                        .foregroundColor(AppColors.secondaryText.opacity(0.7))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text("No meal planned")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
    }
}
