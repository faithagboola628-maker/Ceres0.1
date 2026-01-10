////
////  AIMealPlanGenerator.swift
////  Ceres0.1
////
////  Created by Faith Agboola on 9/18/25.
////
//
//import SwiftUI
//
//struct AIMealPlanGenerator: View {
//    @EnvironmentObject var recipeStore: RecipeStore
//    @Environment(\.dismiss) private var dismiss
//    @StateObject private var geminiService = GeminiService()
//    @State private var days = 7
//    @State private var selectedRestrictions: [DietaryRestriction] = []
//    @State private var isLoading = false
//    @State private var generatedPlan: String = ""
//    @State private var showGeneratedPlan = false
//    @State private var errorMessage: String?
//    
//    var body: some View {
//        NavigationView {
//            if showGeneratedPlan {
//                GeneratedPlanView(
//                    plan: generatedPlan,
//                    onSave: saveMealPlan,
//                    onRegenerate: regeneratePlan,
//                    isLoading: isLoading
//                )
//            } else {
//                Form {
//                    Section("Plan Duration") {
//                        Stepper("Days: \(days)", value: $days, in: 1...14)
//                    }
//                    
//                    Section("Dietary Restrictions") {
//                        ForEach(DietaryRestriction.allCases, id: \.self) { restriction in
//                            HStack {
//                                Text(restriction.rawValue)
//                                Spacer()
//                                if selectedRestrictions.contains(restriction) {
//                                    Image(systemName: "checkmark")
//                                        .foregroundColor(.blue)
//                                }
//                            }
//                            .contentShape(Rectangle())
//                            .onTapGesture {
//                                if selectedRestrictions.contains(restriction) {
//                                    selectedRestrictions.removeAll { $0 == restriction }
//                                } else {
//                                    selectedRestrictions.append(restriction)
//                                }
//                            }
//                        }
//                    }
//                    
//                    Section {
//                        Button(action: generateMealPlan) {
//                            HStack {
//                                if isLoading {
//                                    ProgressView()
//                                        .scaleEffect(0.8)
//                                }
//                                Text(isLoading ? "Generating..." : "Generate Meal Plan")
//                            }
//                        }
//                        .frame(maxWidth: .infinity)
//                        .disabled(isLoading)
//                    }
//                    
//                    if let errorMessage = errorMessage {
//                        Section {
//                            Text(errorMessage)
//                                .foregroundColor(.red)
//                                .font(.caption)
//                        }
//                    }
//                }
//                .navigationTitle("AI Meal Plan")
//                .navigationBarTitleDisplayMode(.inline)
//                .toolbar {
//                    ToolbarItem(placement: .navigationBarLeading) {
//                        Button("Cancel") { dismiss() }
//                    }
//                }
//            }
//        }
//    }
//    
//    private func generateMealPlan() {
//        isLoading = true
//        errorMessage = nil
//        
//        Task {
//            do {
//                let plan = try await geminiService.generateMealPlan(
//                    days: days,
//                    restrictions: selectedRestrictions
//                )
//                
//                await MainActor.run {
//                    generatedPlan = plan
//                    showGeneratedPlan = true
//                    isLoading = false
//                }
//            } catch {
//                await MainActor.run {
//                    errorMessage = "Failed to generate meal plan: \(error.localizedDescription)"
//                    isLoading = false
//                }
//            }
//        }
//    }
//    
//    private func regeneratePlan() {
//        showGeneratedPlan = false
//        generateMealPlan()
//    }
//    
//    private func saveMealPlan() {
//        let newPlan = recipeStore.generateAIMealPlan(days: days, restrictions: selectedRestrictions)
//        recipeStore.mealPlans.append(newPlan)
//        dismiss()
//    }
//}
//
//struct GeneratedPlanView: View {
//    let plan: String
//    let onSave: () -> Void
//    let onRegenerate: () -> Void
//    let isLoading: Bool
//    
//    var body: some View {
//        VStack {
//            ScrollView {
//                VStack(alignment: .leading, spacing: 16) {
//                    Text("Generated Meal Plan")
//                        .font(.title2)
//                        .fontWeight(.bold)
//                        .padding(.horizontal)
//                    
//                    Text(plan)
//                        .padding(.horizontal)
//                        .lineLimit(nil)
//                }
//                .padding(.vertical)
//            }
//            
//            HStack(spacing: 16) {
//                Button("Regenerate") {
//                    onRegenerate()
//                }
//                .buttonStyle(.bordered)
//                .disabled(isLoading)
//                
//                Button("Save Plan") {
//                    onSave()
//                }
//                .buttonStyle(.borderedProminent)
//                .disabled(isLoading)
//            }
//            .padding()
//        }
//        .navigationTitle("AI Meal Plan")
//        .navigationBarTitleDisplayMode(.inline)
//        .toolbar {
//            ToolbarItem(placement: .navigationBarLeading) {
//                Button("Back") {
//                    // This will be handled by the parent view
//                }
//            }
//        }
//    }
//}
