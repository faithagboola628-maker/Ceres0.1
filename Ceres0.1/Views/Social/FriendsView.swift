//
//  FriendsView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI

struct FriendsView: View {
    @Environment(RecipeStore.self) private var recipeStore

    var body: some View {
        NavigationView {
            List(recipeStore.users) { user in
                HStack {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 50, height: 50)
                        .overlay(
                            Image(systemName: "person")
                                .foregroundColor(.gray)
                        )
                    
                    VStack(alignment: .leading) {
                        Text(user.username)
                            .font(.headline)
                        Text("\(user.followers) followers • \(user.following) following")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button(user.isFollowed ? "Following" : "Follow") {}
                        .buttonStyle(.borderedProminent)
                        .font(.caption)
                }
            }
            .navigationTitle("Friends")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Find Friends") {}
                }
            }
        }
    }
}
