//
//  GroceryListView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI

struct GroceryListView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @State private var showingAddItem = false
    @State private var showingClearAlert = false
    @State private var navigateToSearch = false
    
    var completedItems: [GroceryItem] {
        recipeStore.groceryItems.filter { $0.isCompleted }
    }
    
    var activeItems: [GroceryItem] {
        recipeStore.groceryItems.filter { !$0.isCompleted }
    }
    
    var totalEstimatedPrice: Double {
        recipeStore.groceryItems.reduce(0) { $0 + ($1.estimatedPrice ?? 0) }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 18) {
                TopSearchButton {
                    navigateToSearch = true
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                if recipeStore.groceryItems.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "cart")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("Your grocery list is empty")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Add items manually or from recipes")
                            .foregroundColor(AppColors.secondaryText)
                        
                        Button(action: { showingAddItem = true }) {
                            Text("Add First Item")
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(AppColors.primary)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal, 40)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        if !activeItems.isEmpty {
                            Section(header: Text("To Buy (\(activeItems.count))")) {
                                ForEach(activeItems) { item in
                                    GroceryItemRow(item: item) {
                                        toggleItemCompletion(item)
                                    }
                                }
                                .onDelete { indexSet in
                                    deleteItems(at: indexSet, from: activeItems)
                                }
                            }
                        }
                        
                        if !completedItems.isEmpty {
                            Section(header: Text("Completed (\(completedItems.count))")) {
                                ForEach(completedItems) { item in
                                    GroceryItemRow(item: item) {
                                        toggleItemCompletion(item)
                                    }
                                }
                                .onDelete { indexSet in
                                    deleteItems(at: indexSet, from: completedItems)
                                }
                            }
                        }
                        
                        if totalEstimatedPrice > 0 {
                            Section {
                                HStack {
                                    Text("Estimated Total")
                                        .fontWeight(.semibold)
                                    Spacer()
                                    Text("$\(totalEstimatedPrice, specifier: "%.2f")")
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundColor(.green)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .background(
                NavigationLink(destination: SearchView().environment(recipeStore), isActive: $navigateToSearch) {
                    EmptyView()
                }
                .hidden()
                .transition(.move(edge: .top).combined(with: .opacity))

     
            )
            
            .navigationTitle("Grocery List")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if !completedItems.isEmpty {
                        Button("Clear Completed") {
                            showingClearAlert = true
                        }
                        .font(.caption)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddItem = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddItem) {
                AddGroceryItemView()
            }
            .alert("Clear Completed Items?", isPresented: $showingClearAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear", role: .destructive) {
                    clearCompletedItems()
                }
            } message: {
                Text("This will remove all \(completedItems.count) completed items from your list.")
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func toggleItemCompletion(_ item: GroceryItem) {
        if let index = recipeStore.groceryItems.firstIndex(where: { $0.id == item.id }) {
            recipeStore.groceryItems[index].isCompleted.toggle()
            recipeStore.saveGroceryList()
        }
    }
    
    private func deleteItems(at offsets: IndexSet, from items: [GroceryItem]) {
        let itemsToDelete = offsets.map { items[$0] }
        for item in itemsToDelete {
            recipeStore.groceryItems.removeAll { $0.id == item.id }
        }
        recipeStore.saveGroceryList()
    }
    
    private func clearCompletedItems() {
        recipeStore.groceryItems.removeAll { $0.isCompleted }
        recipeStore.saveGroceryList()
    }
}
// MARK: - Grocery Item Row

struct GroceryItemRow: View {

    let item: GroceryItem
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Checkbox
            Button(action: onToggle) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(item.isCompleted ? .green : AppColors.secondaryText)
                    .font(.title2)
            }
            .buttonStyle(.plain)
            
            // Item Details
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.body)
                    .strikethrough(item.isCompleted)
                    .foregroundColor(item.isCompleted ? AppColors.secondaryText : AppColors.text)
                
                HStack {
                    if !item.quantity.isEmpty {
                        Text(item.quantity)
                            .font(.caption)
                            .foregroundColor(AppColors.secondaryText)
                    }
                    
                    if !item.category.isEmpty && item.category != "From Recipe" {
                        Text("•")
                            .font(.caption)
                            .foregroundColor(AppColors.secondaryText)
                        Text(item.category)
                            .font(.caption)
                            .foregroundColor(AppColors.secondaryText)
                    }
                }
            }
            
            Spacer()
            
            // Price
            if let price = item.estimatedPrice {
                Text("$\(price, specifier: "%.2f")")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Add Grocery Item View

struct AddGroceryItemView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var quantity = ""
    @State private var category = "Other"
    @State private var estimatedPrice = ""
    
    let categories = [
        "Produce", "Meat & Seafood", "Dairy & Eggs", "Bakery",
        "Pantry", "Frozen", "Beverages", "Snacks", "Other"
    ]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Item Details")) {
                    TextField("Item name", text: $name)
                        .autocapitalization(.words)
                    
                    TextField("Quantity (e.g., 2 lbs, 1 box)", text: $quantity)
                }
                
                Section(header: Text("Category")) {
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                }
                
                Section(header: Text("Estimated Price (Optional)")) {
                    HStack {
                        Text("$")
                            .foregroundColor(AppColors.secondaryText)
                        TextField("0.00", text: $estimatedPrice)
                            .keyboardType(.decimalPad)
                    }
                }
            }
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addItem()
                    }
                    .fontWeight(.semibold)
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func addItem() {
        let price = Double(estimatedPrice)
        
        let newItem = GroceryItem(
            name: name,
            quantity: quantity,
            category: category,
            isCompleted: false,
            estimatedPrice: price
        )
        
        recipeStore.groceryItems.append(newItem)
        recipeStore.saveGroceryList()
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    GroceryListView()
        .environment(RecipeStore())
}






