//
//  GeminiService.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 10/21/25.
//

import SwiftUI
import UIKit
import FirebaseAI
import Foundation

@MainActor
final class GeminiService: ObservableObject {

    // MARK: - Properties
    private let model: GenerativeModel

    init(modelName: String = "gemini-2.0-flash") {
        // Initialize Firebase AI model
        self.model = FirebaseAI.firebaseAI().generativeModel(modelName: modelName)
    }

    // MARK: - prompt response
    func getResponse(prompt: String) async throws -> String {
        let response = try await model.generateContent(prompt)
        return response.text ?? ""
    }

    // MARK: - Generateing Meal Plan
    func generateMealPlan(days: Int, restrictions: [DietaryRestriction]) async throws -> String {
        let restrictionsText = restrictions.isEmpty
            ? "no dietary restrictions"
            : restrictions.map { $0.rawValue }.joined(separator: ", ")

        let prompt = """
        Generate a \(days)-day meal plan for someone with \(restrictionsText).

        For each day, provide:
        - Breakfast
        - Lunch
        - Dinner
        - Optional snack

        Format the response as a structured meal plan with clear day separations.
        Include brief descriptions of each meal and any cooking tips.
        Make sure all meals are appropriate for the dietary restrictions mentioned.
        """

        return try await getResponse(prompt: prompt)
    }
//
//    // MARK: - Recipe Suggestions
//    func generateRecipeSuggestions(
//        ingredients: [String],
//        dietaryRestrictions: [DietaryRestriction] = []
//    ) async throws -> String {
//        let ingredientsText = ingredients.joined(separator: ", ")
//        let restrictionsText = dietaryRestrictions.isEmpty
//            ? "no dietary restrictions"
//            : dietaryRestrictions.map { $0.rawValue }.joined(separator: ", ")
//
//        let prompt = """
//        Suggest 3-5 recipes that can be made with these ingredients: \(ingredientsText)
//
//        Dietary restrictions: \(restrictionsText)
//
//        For each recipe, provide:
//        - Recipe name
//        - Brief description
//        - Main ingredients needed (from the provided list)
//        - Additional ingredients needed
//        - Cooking time
//        - Difficulty level
//        - Brief cooking instructions
//
//        Format each recipe clearly and make sure they're appropriate for the dietary restrictions.
//        """
//
//        return try await generateResponse(prompt: prompt)
//    }

    // MARK: - Chat
    func AIAssistaint(message: String) async throws -> String {
        let prompt = """
        You are a helpful cooking and meal planning assistant. Only talk about cooking related topics.
        If asked about something irrelevant, briefly tell the user you cannot discuss that, and \n include a fun fact about food.
        Respond to this message: \(message)

        Be concise but informative.
        """
        return try await getResponse(prompt: prompt)
    }
    // MARK: - Scan Fridge
    func scanFridgeImage(_ image: UIImage) async throws -> String {
        guard let resizedImage = resizeImage(image, maxDimension: 800) else {
            throw NSError(domain: "FirebaseAIService", code: -1,
                          userInfo: [NSLocalizedDescriptionKey: "Failed to resize"])
        }
        
        guard let jpegData = resizedImage.jpegData(compressionQuality: 0.8) else {
            throw NSError(domain: "FirebaseAIService", code: -1,
                          userInfo: [NSLocalizedDescriptionKey: "Failed to compress"])
        }
        
        print("Image data size: \(jpegData.count / 1024)KB")

        let imagePart = InlineDataPart(data: jpegData, mimeType: "image/jpeg")
        
        let prompt = "List every food you can identify in this photo"

        // streaming
        var fullText = ""
        let stream = try model.generateContentStream(prompt, imagePart)
        
        for try await chunk in stream {
            if let text = chunk.text {
                fullText += text
                print("Received chunk: \(text)")
            }
        }
        
        print("Full response received")
        return fullText
    }

    func scanMultipleFridgeImages(_ images: [UIImage]) async throws -> String {
        guard !images.isEmpty else {
            throw NSError(domain: "FirebaseAIService",
                          code: -1,
                          userInfo: [NSLocalizedDescriptionKey: "No images provided"])
        }
        
        // Resize and compress all images
        var imageParts: [InlineDataPart] = []
        var totalSize = 0
        
        for (index, image) in images.enumerated() {
            guard let resizedImage = resizeImage(image, maxDimension: 800) else {
                print("Failed to resize image \(index + 1)")
                continue
            }
            
            guard let jpegData = resizedImage.jpegData(compressionQuality: 0.5) else {
                print("Failed to compress image \(index + 1)")
                continue
            }
            
            totalSize += jpegData.count
            print("Image \(index + 1) size: \(jpegData.count / 1024)KB")
            
            let imagePart = InlineDataPart(data: jpegData, mimeType: "image/jpeg")
            imageParts.append(imagePart)
        }
        
        print("Total images: \(imageParts.count), Total size: \(totalSize / 1024)KB")
        
        let prompt = """
        These are \(imageParts.count) photo\(imageParts.count == 1 ? "" : "s") of the same refrigerator from different angles or sections.
        Analyze all photos and identify every food item you can see across all images.
        
        The same item might appear in multiple photos only list it ONCE
        Include items even if partially visible or partially blocked
        If you see partial text (like "...ilk" or "Yog..."), make educated guesses
        Group similar items (e.g., if you see 3 apples, list as "Apples, quantity: 3")
        
        For each item provide
        common food name
        quantity ("2 bottles", "1 lb")
        category (Produce, Meat & Seafood, Dairy & Eggs, Pantry, Frozen, Beverages, Condiments, Other)
        
        Return ONLY valid JSON in this exact format with no markdown formatting
        {
          "recognized": [
            { "name": "milk", "quantity": "1 gallon", "category": "Dairy & Eggs" },
            { "name": "chicken breast", "quantity": "2 lbs", "category": "Meat & Seafood" }
          ]
        }
        """
        
        // Send all the images in one request
        var fullText = ""
        let stream: AsyncThrowingStream<GenerateContentResponse, Error>
        
        // Build the call with all the image parts
        switch imageParts.count {
        case 1:
            stream = try model.generateContentStream(prompt, imageParts[0])
        case 2:
            stream = try model.generateContentStream(prompt, imageParts[0], imageParts[1])
        case 3:
            stream = try model.generateContentStream(prompt, imageParts[0], imageParts[1], imageParts[2])
        case 4:
            stream = try model.generateContentStream(prompt, imageParts[0], imageParts[1], imageParts[2], imageParts[3])
        case 5:
            stream = try model.generateContentStream(prompt, imageParts[0], imageParts[1], imageParts[2], imageParts[3], imageParts[4])
        default:
            print("Warning: Only processing first 5 images")
            stream = try model.generateContentStream(prompt, imageParts[0], imageParts[1], imageParts[2], imageParts[3], imageParts[4])
        }
        
        for try await chunk in stream {
            if let text = chunk.text {
                fullText += text
            }
        }
        
        print("Multi-image scan AI response:", fullText)
        return fullText
    }


    private func resizeImage(_ image: UIImage, maxDimension: CGFloat) -> UIImage? {
        let size = image.size
        let aspectRatio = size.width / size.height

        var newSize: CGSize
        if size.width > size.height {
            newSize = CGSize(width: maxDimension, height: maxDimension / aspectRatio)
        } else {
            newSize = CGSize(width: maxDimension * aspectRatio, height: maxDimension)
        }

        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return resizedImage
    }
}
