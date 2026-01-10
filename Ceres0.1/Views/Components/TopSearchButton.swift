//
//  TopSearchButton.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 11/13/25.
//

import SwiftUI

struct TopSearchButton: View {
    var placeholder: String = "Search for recipes"
    var onTap: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            Text(placeholder)
                .foregroundColor(.gray)
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
        .onTapGesture {
            onTap()
        }
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(Text("Search"))
    }
}

#Preview {
    TopSearchButton(placeholder: "Search for recipes") { }
        .padding()
        .background(Color(.systemGroupedBackground))
}






