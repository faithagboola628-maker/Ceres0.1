//
////
////  ScanFridgeView.swift
////  Ceres0.1
////
////  Created by Faith Agboola on 12/19/25.
////
//
//import SwiftUI
//import UIKit
//import FirebaseAppCheck
//
//struct ScanFridgeView: View {
//    @EnvironmentObject var recipeStore: RecipeStore
//    @Environment(\.dismiss) private var dismiss
//    
//    @StateObject private var geminiService = GeminiService()
//    @State private var showingCamera = false
//    @State private var showingImagePicker = false
//    @State private var scannedImage: UIImage?
//    @State private var isProcessing = false
//    @State private var scannedItems: [ScannedItem] = []
//    @State private var showingResults = false
//    @State private var errorMessage: String?
//    @State private var scanTask: Task<Void, Never>?
//    
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 20) {
//                if !showingResults {
//                    // Camera/Photo Selection
//                    VStack(spacing: 30) {
//                        Image(systemName: "camera.metering.multispot")
//                            .font(.system(size: 80))
//                            .foregroundColor(.blue)
//                        
//                        Text("Scan Your Fridge")
//                            .font(.title)
//                            .fontWeight(.bold)
//                        
//                        Text("Take a photo of your fridge to automatically identify and add items to your inventory")
//                            .foregroundColor(.secondary)
//                            .multilineTextAlignment(.center)
//                            .padding(.horizontal)
//                        
//                        VStack(spacing: 16) {
//                            Button(action: {
//                                showingCamera = true
//                            }) {
//                                HStack {
//                                    Image(systemName: "camera.fill")
//                                    Text("Take Photo")
//                                }
//                                .font(.headline)
//                                .foregroundColor(.white)
//                                .frame(maxWidth: .infinity)
//                                .padding()
//                                .background(Color.blue)
//                                .cornerRadius(12)
//                            }
//                            
//                            Button(action: {
//                                showingImagePicker = true
//                            }) {
//                                HStack {
//                                    Image(systemName: "photo.fill")
//                                    Text("Choose from Library")
//                                }
//                                .font(.headline)
//                                .foregroundColor(.blue)
//                                .frame(maxWidth: .infinity)
//                                .padding()
//                                .background(Color.blue.opacity(0.1))
//                                .cornerRadius(12)
//                            }
//                        }
//                        .padding(.horizontal)
//                    }
//                    .padding()
//                } else {
//                    // Results View
//                    ScrollView {
//                        VStack(alignment: .leading, spacing: 16) {
//                            if let image = scannedImage {
//                                Image(uiImage: image)
//                                    .resizable()
//                                    .scaledToFit()
//                                    .frame(maxHeight: 200)
//                                    .cornerRadius(12)
//                            }
//                            
//                            Text("Found \(scannedItems.count) items")
//                                .font(.headline)
//                                .padding(.top)
//                            
//                            ForEach(scannedItems.indices, id: \.self) { index in
//                                ScannedItemRow(item: $scannedItems[index])
//                            }
//                            
//                            Button(action: {
//                                addItemsToInventory()
//                            }) {
//                                HStack {
//                                    Image(systemName: "checkmark.circle.fill")
//                                    Text("Add All to Inventory")
//                                }
//                                .font(.headline)
//                                .foregroundColor(.white)
//                                .frame(maxWidth: .infinity)
//                                .padding()
//                                .background(Color.green)
//                                .cornerRadius(12)
//                            }
//                            .padding(.top)
//                        }
//                        .padding()
//                    }
//                }
//                
//                if isProcessing {
//                    VStack(spacing: 12) {
//                        ProgressView()
//                            .scaleEffect(1.5)
//                        Text("Analyzing fridge contents...")
//                            .font(.headline)
//                        Text("This may take a few moments")
//                            .font(.caption)
//                            .foregroundColor(.secondary)
//                    }
//                    .frame(maxWidth: .infinity, maxHeight: .infinity)
//                    .background(Color.black.opacity(0.1))
//                }
//            }
//            .navigationTitle("Scan Fridge")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    Button("Cancel") {
//                        dismiss()
//                    }
//                }
//            }
//            .sheet(isPresented: $showingCamera) {
//                FridgeImagePicker(sourceType: .camera, selectedImage: $scannedImage)
//            }
//            .sheet(isPresented: $showingImagePicker) {
//                FridgeImagePicker(sourceType: .photoLibrary, selectedImage: $scannedImage)
//            }
//            .onChange(of: scannedImage) { _, newImage in
//                if let image = newImage {
//                    processImage(image)
//                }
//            }
//            .alert("Error", isPresented: .constant(errorMessage != nil)) {
//                Button("OK") {
//                    errorMessage = nil
//                }
//            } message: {
//                if let error = errorMessage {
//                    Text(error)
//                }
//            }
//        }
//    }
//    
//    private func processImage(_ image: UIImage) {
//        isProcessing = true
//        errorMessage = nil
//        
//        // No need to resize here - the service handles it
//        scanTask?.cancel()
//        scanTask = Task {
//            do {
//                let appCheck = AppCheck.appCheck()
//                let token = try await appCheck.token(forcingRefresh: false)
//                print("AppCheck token being used: \(token.token)")
//
//                let response = try await geminiService.scanFridgeImage(image) // Pass original image
//
//                await MainActor.run {
//                    parseResponse(response)
//                    isProcessing = false
//                    showingResults = true
//                }
//            } catch {
//                if Task.isCancelled { return }
//
//                await MainActor.run {
//                    errorMessage = "Failed to scan fridge: \(error.localizedDescription)"
//                    isProcessing = false
//                }
//            }
//        }
//    }
//    
//    private func parseResponse(_ response: String) {
//        // Try to parse JSON response
//        if let jsonData = response.data(using: .utf8),
//           let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
//           let recognized = json["recognized"] as? [[String: String]] {
//            
//            scannedItems = recognized.compactMap { item in
//                guard let name = item["name"],
//                      let category = item["category"] else {
//                    return nil
//                }
//                return ScannedItem(
//                    name: name,
//                    quantity: item["quantity"] ?? "",
//                    category: category
//                )
//            }
//        } else {
//            // Fallback: try to extract items from text response
//            scannedItems = extractItemsFromText(response)
//        }
//    }
//    
//    private func extractItemsFromText(_ text: String) -> [ScannedItem] {
//        // Simple text parsing fallback
//        var items: [ScannedItem] = []
//        let lines = text.components(separatedBy: .newlines)
//        
//        for line in lines {
//            let trimmed = line.trimmingCharacters(in: .whitespaces)
//            if !trimmed.isEmpty && trimmed.count < 100 {
//                // Try to extract name and category
//                let parts = trimmed.components(separatedBy: "-")
//                if parts.count >= 1 {
//                    let name = parts[0].trimmingCharacters(in: .whitespaces)
//                    if !name.isEmpty {
//                        items.append(ScannedItem(
//                            name: name,
//                            quantity: parts.count > 1 ? parts[1].trimmingCharacters(in: .whitespaces) : "",
//                            category: "Other"
//                        ))
//                    }
//                }
//            }
//        }
//        
//        return items
//    }
//    
//    private func addItemsToInventory() {
//        for item in scannedItems {
//            let inventoryItem = InventoryItem(
//                name: item.name,
//                quantity: item.quantity,
//                expirationDate: nil,
//                purchasePrice: nil,
//                category: item.category
//            )
//            recipeStore.inventoryItems.append(inventoryItem)
//        }
//        recipeStore.saveInventory()
//        dismiss()
//    }
//}
//
//struct ScannedItem: Identifiable {
//    let id = UUID()
//    var name: String
//    var quantity: String
//    var category: String
//}
//
//struct ScannedItemRow: View {
//    @Binding var item: ScannedItem
//    
//    let categories = [
//        "Produce", "Meat & Seafood", "Dairy & Eggs", "Pantry",
//        "Frozen", "Beverages", "Condiments", "Other"
//    ]
//    
//    var body: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            TextField("Item name", text: $item.name)
//                .textFieldStyle(.roundedBorder)
//            
//            HStack {
//                TextField("Quantity (optional)", text: $item.quantity)
//                    .textFieldStyle(.roundedBorder)
//                
//                Picker("Category", selection: $item.category) {
//                    ForEach(categories, id: \.self) { category in
//                        Text(category).tag(category)
//                    }
//                }
//                .pickerStyle(.menu)
//            }
//        }
//        .padding()
//        .background(Color(.systemGray6))
//        .cornerRadius(12)
//    }
//}
//
//// MARK: - Fridge Image Picker (renamed to avoid conflict)
//
//struct FridgeImagePicker: UIViewControllerRepresentable {
//    let sourceType: UIImagePickerController.SourceType
//    @Binding var selectedImage: UIImage?
//    @Environment(\.dismiss) private var dismiss
//    
//    func makeUIViewController(context: Context) -> UIImagePickerController {
//        let picker = UIImagePickerController()
//        picker.sourceType = sourceType
//        picker.delegate = context.coordinator
//        return picker
//    }
//    
//    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
//    
//    func makeCoordinator() -> Coordinator {
//        Coordinator(self)
//    }
//    
//    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
//        let parent: FridgeImagePicker
//        
//        init(_ parent: FridgeImagePicker) {
//            self.parent = parent
//        }
//        
//        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
//            if let image = info[.originalImage] as? UIImage {
//                parent.selectedImage = image
//            }
//            parent.dismiss()
//        }
//        
//        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
//            parent.dismiss()
//        }
//    }
//}
//
//#Preview {
//    ScanFridgeView()
//        .environmentObject(RecipeStore())
//}






//
//  ScanFridgeView.swift
//  Ceres0.1
//
//  Multi-photo scanning - single request implementation
//

import SwiftUI
import UIKit
import FirebaseAppCheck

struct ScanFridgeView: View {
    @Environment(RecipeStore.self) private var recipeStore
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var geminiService = GeminiService()
    @State private var showingCamera = false
    @State private var showingImagePicker = false
    @State private var scannedImages: [UIImage] = []
    @State private var isProcessing = false
    @State private var scannedItems: [ScannedItem] = []
    @State private var showingResults = false
    @State private var errorMessage: String?
    @State private var scanTask: Task<Void, Never>?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if !showingResults {
                    scanningView
                } else {
                    resultsView
                }
                
                if isProcessing {
                    processingOverlay
                }
            }
            .navigationTitle("Scan Fridge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingCamera) {
                FridgeImagePicker(sourceType: .camera, selectedImage: Binding(
                    get: { nil },
                    set: { newImage in
                        if let image = newImage {
                            handleNewImage(image)
                        }
                    }
                ))
            }
            .sheet(isPresented: $showingImagePicker) {
                FridgeImagePicker(sourceType: .photoLibrary, selectedImage: Binding(
                    get: { nil },
                    set: { newImage in
                        if let image = newImage {
                            handleNewImage(image)
                        }
                    }
                ))
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                if let error = errorMessage {
                    Text(error)
                }
            }
        }
    }
    
    // MARK: - Scanning View
    
    private var scanningView: some View {
        ScrollView {
            VStack(spacing: 30) {
                // Header
                if scannedImages.isEmpty {
                    Image(systemName: "camera.metering.multispot")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("Scan Your Fridge")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Take photos of different sections for best results")
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)
                        
                        Text("\(scannedImages.count) photo\(scannedImages.count == 1 ? "" : "s") captured")
                            .font(.headline)
                        
                        Text("Add more sections or process what you have")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Show thumbnails
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(Array(scannedImages.enumerated()), id: \.offset) { index, image in
                                VStack {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 100, height: 100)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                    
                                    Button(action: {
                                        removeImage(at: index)
                                    }) {
                                        Label("Remove", systemImage: "xmark.circle.fill")
                                            .font(.caption)
                                            .foregroundColor(.red)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                // Scanning Tips
                if scannedImages.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Scanning Tips:")
                            .font(.headline)
                        
                        tipRow(icon: "1.circle.fill", text: "Scan top shelf first")
                        tipRow(icon: "2.circle.fill", text: "Then scan middle shelves")
                        tipRow(icon: "3.circle.fill", text: "Don't forget drawers and door")
                        tipRow(icon: "4.circle.fill", text: "Multiple photos = better results")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                
                // Action Buttons
                VStack(spacing: 16) {
                    if scannedImages.isEmpty {
                        Button(action: {
                            showingCamera = true
                        }) {
                            HStack {
                                Image(systemName: "camera.fill")
                                Text("Take Photo")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                        }
                        
                        Button(action: {
                            showingImagePicker = true
                        }) {
                            HStack {
                                Image(systemName: "photo.fill")
                                Text("Choose from Library")
                            }
                            .font(.headline)
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                        }
                    } else {
                        Button(action: {
                            showingCamera = true
                        }) {
                            HStack {
                                Image(systemName: "camera.fill")
                                Text("Scan Another Section")
                            }
                            .font(.headline)
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                        }
                        
                        Button(action: {
                            processAllImages()
                        }) {
                            HStack {
                                Image(systemName: "sparkles")
                                Text("Analyze All Photos")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
    }
    
    // MARK: - Results View
    
    private var resultsView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Show scanned images summary
                if !scannedImages.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(scannedImages.enumerated()), id: \.offset) { index, image in
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 80, height: 80)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                // Results header
                HStack {
                    VStack(alignment: .leading) {
                        Text("Found \(scannedItems.count) items")
                            .font(.headline)
                        Text("From \(scannedImages.count) photo\(scannedImages.count == 1 ? "" : "s")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button("Scan More") {
                        showingResults = false
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal)
                .padding(.top)
                
                // Scanned items
                ForEach(scannedItems.indices, id: \.self) { index in
                    ScannedItemRow(item: $scannedItems[index])
                        .padding(.horizontal)
                }
                
                // Manual add section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Missing something?")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    Text("Tap items below to quickly add:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                    
                    let commonItems = [
                        "Eggs", "Butter", "Milk", "Cheese",
                        "Bread", "Yogurt", "Onions", "Garlic",
                        "Tomatoes", "Lettuce", "Carrots", "Potatoes"
                    ]
                    
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 8) {
                        ForEach(commonItems, id: \.self) { item in
                            Button(action: {
                                quickAddItem(item)
                            }) {
                                Text(item)
                                    .font(.subheadline)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 12)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
                
                Button(action: {
                    addItemsToInventory()
                }) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Add All to Inventory")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.top)
            }
        }
    }
    
    // MARK: - Processing Overlay
    
    private var processingOverlay: some View {
        VStack(spacing: 12) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Analyzing \(scannedImages.count) photo\(scannedImages.count == 1 ? "" : "s")...")
                .font(.headline)
            Text("This may take a moment")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.1))
    }
    
    // MARK: - Helper Views
    
    private func tipRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .font(.title3)
            Text(text)
                .font(.subheadline)
            Spacer()
        }
    }
    
    // MARK: - Image Handling
    
    private func handleNewImage(_ image: UIImage) {
        scannedImages.append(image)
    }
    
    private func removeImage(at index: Int) {
        scannedImages.remove(at: index)
    }
    
    // MARK: - Processing (Single Request for All Images)
    
    private func processAllImages() {
        isProcessing = true
        errorMessage = nil
        
        scanTask?.cancel()
        scanTask = Task {
            do {
                // Send ALL images in a single request
                let response = try await geminiService.scanMultipleFridgeImages(scannedImages)
                let items = parseResponse(response)
                
                await MainActor.run {
                    scannedItems = items
                    isProcessing = false
                    showingResults = true
                }
            } catch {
                if Task.isCancelled { return }
                
                await MainActor.run {
                    errorMessage = "Failed to scan images: \(error.localizedDescription)"
                    isProcessing = false
                }
            }
        }
    }
    
    private func parseResponse(_ response: String) -> [ScannedItem] {
        print("Raw AI response: \(response)")
        
        // Clean the response - remove markdown code blocks if present
        var cleanedResponse = response
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Try to find JSON object in the response
        if let jsonStart = cleanedResponse.firstIndex(of: "{"),
           let jsonEnd = cleanedResponse.lastIndex(of: "}") {
            cleanedResponse = String(cleanedResponse[jsonStart...jsonEnd])
        }
        
        print("Cleaned response: \(cleanedResponse)")
        
        // Try to parse JSON response
        if let jsonData = cleanedResponse.data(using: .utf8) {
            do {
                let json = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any]
                
                if let recognized = json?["recognized"] as? [[String: Any]] {
                    print("Successfully parsed JSON with \(recognized.count) items")
                    
                    return recognized.compactMap { item in
                        guard let name = item["name"] as? String,
                              let category = item["category"] as? String else {
                            print("Missing name or category in item: \(item)")
                            return nil
                        }
                        
                        let quantity = item["quantity"] as? String ?? ""
                        
                        return ScannedItem(
                            name: name,
                            quantity: quantity,
                            category: category
                        )
                    }
                }
            } catch {
                print("JSON parsing error: \(error)")
            }
        }
        
        // Fallback: extract items from text
        print("Falling back to text extraction")
        return extractItemsFromText(response)
    }
    
    private func extractItemsFromText(_ text: String) -> [ScannedItem] {
        var items: [ScannedItem] = []
        let lines = text.components(separatedBy: .newlines)
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if !trimmed.isEmpty && trimmed.count < 100 {
                let parts = trimmed.components(separatedBy: "-")
                if parts.count >= 1 {
                    let name = parts[0].trimmingCharacters(in: .whitespaces)
                    if !name.isEmpty {
                        items.append(ScannedItem(
                            name: name,
                            quantity: parts.count > 1 ? parts[1].trimmingCharacters(in: .whitespaces) : "",
                            category: "Other"
                        ))
                    }
                }
            }
        }
        
        return items
    }
    
    private func quickAddItem(_ itemName: String) {
        let newItem = ScannedItem(
            name: itemName,
            quantity: "",
            category: categorizeItem(itemName)
        )
        scannedItems.append(newItem)
    }
    
    private func categorizeItem(_ name: String) -> String {
        let lowercased = name.lowercased()
        
        if ["eggs", "butter", "milk", "cheese", "yogurt"].contains(lowercased) {
            return "Dairy & Eggs"
        } else if ["bread", "rice", "pasta"].contains(lowercased) {
            return "Pantry"
        } else if ["lettuce", "tomatoes", "carrots", "onions", "garlic", "potatoes"].contains(lowercased) {
            return "Produce"
        } else {
            return "Other"
        }
    }
    
    private func addItemsToInventory() {
        for item in scannedItems {
            let inventoryItem = InventoryItem(
                name: item.name,
                quantity: item.quantity,
                expirationDate: nil,
                purchasePrice: nil,
                category: item.category
            )
            recipeStore.inventoryItems.append(inventoryItem)
        }
        recipeStore.saveInventory()
        dismiss()
    }
}

// MARK: - Supporting Types

struct ScannedItem: Identifiable {
    let id = UUID()
    var name: String
    var quantity: String
    var category: String
}

struct ScannedItemRow: View {
    @Binding var item: ScannedItem
    
    let categories = [
        "Produce", "Meat & Seafood", "Dairy & Eggs", "Pantry",
        "Frozen", "Beverages", "Condiments", "Other"
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Item name", text: $item.name)
                .textFieldStyle(.roundedBorder)
            
            HStack {
                TextField("Quantity (optional)", text: $item.quantity)
                    .textFieldStyle(.roundedBorder)
                
                Picker("Category", selection: $item.category) {
                    ForEach(categories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
                .pickerStyle(.menu)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Image Picker

struct FridgeImagePicker: UIViewControllerRepresentable {
    let sourceType: UIImagePickerController.SourceType
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: FridgeImagePicker
        
        init(_ parent: FridgeImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

// MARK: - Preview

#Preview {
    ScanFridgeView()
        .environment(RecipeStore())
}
