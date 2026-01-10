//
//  UniversalSearchBar.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 12/26/25.
//


//
//  UniversalSearchBar.swift
//  Ceres0.1
//
//  Search bar component with horizontal filter chips
//

import SwiftUI

struct UniversalSearchBar: View {
    @Binding var searchText: String
    @Binding var selectedFilters: Set<String>
    let availableFilters: [String]
    let placeholder: String
    let onSearch: () -> Void
    
    init(
        searchText: Binding<String>,
        selectedFilters: Binding<Set<String>>,
        availableFilters: [String],
        placeholder: String = "Search recipes...",
        onSearch: @escaping () -> Void = {}
    ) {
        self._searchText = searchText
        self._selectedFilters = selectedFilters
        self.availableFilters = availableFilters
        self.placeholder = placeholder
        self.onSearch = onSearch
    }
    
    var body: some View {
        VStack(spacing: AppSpacing.small) {
            // Search Bar
            HStack(spacing: AppSpacing.small) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(AppColors.secondaryText)
                        .font(.system(size: 16))
                    
                    TextField(placeholder, text: $searchText)
                        .font(AppFonts.body)
                        .foregroundColor(AppColors.text)
                        .autocapitalization(.none)
                        .onChange(of: searchText) { _, _ in
                            onSearch()
                        }
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                            onSearch()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(AppColors.secondaryText)
                                .font(.system(size: 16))
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)

                .accessibilityAddTraits(.isButton)
                .accessibilityLabel(Text("Search"))
                
                // Filter button showing count
                if !selectedFilters.isEmpty {
                    Button(action: {
                        selectedFilters.removeAll()
                        onSearch()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "line.3.horizontal.decrease.circle.fill")
                                .font(.system(size: 16))
                            Text("\(selectedFilters.count)")
                                .font(AppFonts.caption)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                        .background(AppColors.primary)
                        .cornerRadius(12)
                    }
                }
            }
            .padding(.horizontal, AppSpacing.medium)
            
            // Filter Chips
            if !availableFilters.isEmpty {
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
        }
        .background(Color(.systemBackground))
    }
    
    private func toggleFilter(_ filter: String) {
        if selectedFilters.contains(filter) {
            selectedFilters.remove(filter)
        } else {
            selectedFilters.insert(filter)
        }
        onSearch()
    }
}

