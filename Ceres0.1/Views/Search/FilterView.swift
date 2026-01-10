//
//  FilterView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI

struct FilterView: View {
    @Binding var selectedFilters: [DietaryRestriction]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(DietaryRestriction.allCases, id: \.self) { restriction in
                    HStack {
                        Text(restriction.rawValue)
                        Spacer()
                        if selectedFilters.contains(restriction) {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if selectedFilters.contains(restriction) {
                            selectedFilters.removeAll { $0 == restriction }
                        } else {
                            selectedFilters.append(restriction)
                        }
                    }
                }
            }
            .navigationTitle("Dietary Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
