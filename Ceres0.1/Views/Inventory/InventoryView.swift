//
//  InventoryView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI

struct InventoryView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @State private var showingAddItem = false
    @State private var selectedCategory = "All"
    @State private var searchText = ""
    @State private var showExpiringOnly = false
    @State private var navigateToSearch = false
    @State private var showingFridgeScanner = false
    
    let categories = ["All", "Produce", "Meat & Seafood", "Dairy & Eggs", "Pantry", "Frozen", "Beverages", "Condiments", "Other"]
    
    var filteredItems: [InventoryItem] {
        var items = recipeStore.inventoryItems
        
        // Filter by category
        if selectedCategory != "All" {
            items = items.filter { $0.category == selectedCategory }
        }
        
        // Filter by search
        if !searchText.isEmpty {
            items = items.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        
        // Filter by expiring soon
        if showExpiringOnly {
            items = items.filter { item in
                guard let expirationDate = item.expirationDate else { return false }
                let daysUntilExpiration = Calendar.current.dateComponents([.day], from: Date(), to: expirationDate).day ?? 999
                return daysUntilExpiration <= 7 && daysUntilExpiration >= 0
            }
        }
        
        return items.sorted { item1, item2 in
            // Sort by expiration date first (nearest first)
            if let date1 = item1.expirationDate, let date2 = item2.expirationDate {
                return date1 < date2
            } else if item1.expirationDate != nil {
                return true
            } else if item2.expirationDate != nil {
                return false
            }
            return item1.name < item2.name
        }
    }
    
    var expiringCount: Int {
        recipeStore.inventoryItems.filter { item in
            guard let expirationDate = item.expirationDate else { return false }
            let daysUntilExpiration = Calendar.current.dateComponents([.day], from: Date(), to: expirationDate).day ?? 999
            return daysUntilExpiration <= 7 && daysUntilExpiration >= 0
        }.count
    }
    
    var expiredCount: Int {
        recipeStore.inventoryItems.filter { item in
            guard let expirationDate = item.expirationDate else { return false }
            return expirationDate < Date()
        }.count
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                TopSearchButton {
                    navigateToSearch = true
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)
                
                if recipeStore.inventoryItems.isEmpty {
                    // Empty State
                    VStack(spacing: 20) {
                        Image(systemName: "archivebox")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("Your inventory is empty")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Start tracking what's in your kitchen")
                            .foregroundColor(AppColors.secondaryText)
                        
                        VStack(spacing: 12) {
                            Button(action: { showingFridgeScanner = true }) {
                                HStack {
                                    Image(systemName: "camera.fill")
                                    Text("Scan Fridge")
                                }
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(AppColors.primary)
                                .cornerRadius(12)
                            }
                            
                            Button(action: { showingAddItem = true }) {
                                Text("Add Item Manually")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(AppColors.secondaryBackground)
                                    .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal, 40)
                    }
                } else {
                    // Alerts Banner
                    if expiringCount > 0 || expiredCount > 0 {
                        VStack(spacing: 8) {
                            if expiredCount > 0 {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(AppColors.error)
                                    Text("\(expiredCount) item\(expiredCount == 1 ? "" : "s") expired")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                }
                                .padding()
                                .background(AppColors.error.opacity(0.1))
                            }
                            
                            if expiringCount > 0 {
                                HStack {
                                    Image(systemName: "clock.fill")
                                        .foregroundColor(AppColors.warning)
                                    Text("\(expiringCount) item\(expiringCount == 1 ? "" : "s") expiring soon")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Button(action: { showExpiringOnly.toggle() }) {
                                        Text(showExpiringOnly ? "Show All" : "View")
                                            .font(.caption)
                                            .fontWeight(.semibold)
                                    }
                                }
                                .padding()
                                .background(AppColors.warning.opacity(0.1))
                            }
                        }
                    }
                    
                    // Search Bar
                    HStack {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(AppColors.secondaryText)
                            TextField("Search inventory...", text: $searchText)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(AppColors.secondaryBackground)
                        .cornerRadius(10)
                    }
                    .padding()
                    
                    // Category Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(categories, id: \.self) { category in
                                Button(action: { selectedCategory = category }) {
                                    Text(category)
                                        .font(.subheadline)
                                        .fontWeight(selectedCategory == category ? .semibold : .regular)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(selectedCategory == category ? AppColors.primary : AppColors.secondaryBackground)
                                        .foregroundColor(selectedCategory == category ? .white : AppColors.text)
                                        .cornerRadius(20)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 8)
                    
                    // Inventory List
                    List {
                        ForEach(filteredItems) { item in
                            InventoryItemRow(item: item)
                        }
                        .onDelete(perform: deleteItems)
                    }
                }
            }
            .navigationTitle("Inventory")
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button(action: { showingFridgeScanner = true }) {
                        Image(systemName: "camera.fill")
                    }
                    
                    Button(action: { showingAddItem = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddItem) {
                AddInventoryItemView()
            }
            .sheet(isPresented: $showingFridgeScanner) {
                ScanFridgeView()
                    .environment(recipeStore)
            }
            .background(
                NavigationLink(destination: SearchView().environment(recipeStore), isActive: $navigateToSearch) {
                    EmptyView()
                }
                .hidden()
            )
        }
    }
    
    private func deleteItems(at offsets: IndexSet) {
        let itemsToDelete = offsets.map { filteredItems[$0] }
        for item in itemsToDelete {
            recipeStore.inventoryItems.removeAll { $0.id == item.id }
        }
        recipeStore.saveInventory()
    }
}

// MARK: - Inventory Item Row

struct InventoryItemRow: View {
    let item: InventoryItem
    
    var daysUntilExpiration: Int? {
        guard let expirationDate = item.expirationDate else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: expirationDate).day
    }
    
    var expirationStatus: (color: Color, text: String)? {
        guard let days = daysUntilExpiration else { return nil }
        
        if days < 0 {
            return (.red, "Expired \(abs(days)) day\(abs(days) == 1 ? "" : "s") ago")
        } else if days == 0 {
            return (.red, "Expires today")
        } else if days <= 3 {
            return (.orange, "Expires in \(days) day\(days == 1 ? "" : "s")")
        } else if days <= 7 {
            return (.yellow, "Expires in \(days) days")
        }
        return nil
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Status Indicator
            Circle()
                .fill(expirationStatus?.color ?? .green)
                .frame(width: 8, height: 8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.body)
                    .fontWeight(.medium)
                
                HStack(spacing: 8) {
                    if !item.quantity.isEmpty {
                        Text(item.quantity)
                            .font(.caption)
                            .foregroundColor(AppColors.secondaryText)
                    }
                    
                    if !item.category.isEmpty {
                        Text("•")
                            .font(.caption)
                            .foregroundColor(AppColors.secondaryText)
                        Text(item.category)
                            .font(.caption)
                            .foregroundColor(AppColors.secondaryText)
                    }
                    
                    if let price = item.purchasePrice {
                        Text("•")
                            .font(.caption)
                            .foregroundColor(AppColors.secondaryText)
                        Text("$\(price, specifier: "%.2f")")
                            .font(.caption)
                            .foregroundColor(AppColors.secondaryText)
                    }
                }
                
                if let status = expirationStatus {
                    Text(status.text)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(status.color)
                } else if let expirationDate = item.expirationDate {
                    Text("Expires \(expirationDate, style: .date)")
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Add Inventory Item View

struct AddInventoryItemView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var quantity = ""
    @State private var category = "Pantry"
    @State private var hasExpirationDate = false
    @State private var expirationDate = Date().addingTimeInterval(7 * 24 * 60 * 60) // 7 days from now
    @State private var purchasePrice = ""
    
    let categories = [
        "Produce", "Meat & Seafood", "Dairy & Eggs", "Pantry",
        "Frozen", "Beverages", "Condiments", "Other"
    ]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Item Details")) {
                    TextField("Item name", text: $name)
                        .autocapitalization(.words)
                    
                    TextField("Quantity (e.g., 2 lbs, 1 box)", text: $quantity)
                    
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                }
                
                Section(header: Text("Expiration")) {
                    Toggle("Has expiration date", isOn: $hasExpirationDate)
                    
                    if hasExpirationDate {
                        DatePicker("Expires on", selection: $expirationDate, displayedComponents: .date)
                    }
                }
                
                Section(header: Text("Purchase Info (Optional)")) {
                    HStack {
                        Text("$")
                            .foregroundColor(AppColors.secondaryText)
                        TextField("0.00", text: $purchasePrice)
                            .keyboardType(.decimalPad)
                    }
                }
                
                Section {
                    Button("Suggest Recipes") {
                        // TODO: Navigate to recipes that use this ingredient
                    }
                    .frame(maxWidth: .infinity)
                    .disabled(name.isEmpty)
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
        let price = Double(purchasePrice)
        
        let newItem = InventoryItem(
            name: name,
            quantity: quantity,
            expirationDate: hasExpirationDate ? expirationDate : nil,
            purchasePrice: price,
            category: category
        )
        
        recipeStore.inventoryItems.append(newItem)
        recipeStore.saveInventory()
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    InventoryView()
        .environment(RecipeStore())
}
