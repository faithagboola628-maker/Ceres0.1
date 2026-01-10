//
//  ChatbotView.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 10/21/25.
//

import SwiftUI
import Foundation

struct ChatMessage: Identifiable {
    let id = UUID()
    let content: String
    let isUser: Bool
    let timestamp: Date
}

struct ChatbotView: View {
    @StateObject private var geminiService = GeminiService()
    @State private var textInput = ""
    @State private var messages: [ChatMessage] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationView {
            VStack {
                // Messages area
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                            
                            if isLoading {
                                HStack {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                    Text("AI is thinking...")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Spacer()
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding(.vertical)
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastMessage = messages.last {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // Error message
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(.horizontal)
                }
                
                // Input area
                HStack(spacing: 12) {
                    TextField("Ask me about cooking, recipes, or meal planning...", text: $textInput)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .onSubmit {
                            sendMessage()
                        }
                    
                    Button(action: sendMessage) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title2)
                            .foregroundColor(textInput.isEmpty ? .gray : AppColors.primary)
                    }
                    .disabled(textInput.isEmpty || isLoading)
                }
                .padding(.horizontal)
                .padding(.bottom, AppSpacing.extraLarge)
                .padding(.bottom, AppSpacing.extraLarge)
                .padding(.bottom, AppSpacing.extraLarge)

            }
            .navigationTitle("AI Assistant")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if messages.isEmpty {
                    addWelcomeMessage()
                }
            }
            .onDisappear {
                cleanup()
            }
        }
    }
    
    private func sendMessage() {
        guard !textInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let userMessage = ChatMessage(
            content: textInput,
            isUser: true,
            timestamp: Date()
        )
        
        messages.append(userMessage)
        let currentInput = textInput
        textInput = ""
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let response = try await geminiService.AIAssistaint(message: currentInput)
                
                await MainActor.run {
                    let aiMessage = ChatMessage(
                        content: response,
                        isUser: false,
                        timestamp: Date()
                    )
                    messages.append(aiMessage)
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to get response: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
    
    private func addWelcomeMessage() {
        let welcomeMessage = ChatMessage(
            content: "Hi! I'm your AI cooking assistant. I can help you with recipes, meal planning, cooking tips, and nutrition advice. What would you like to know?",
            isUser: false,
            timestamp: Date()
        )
        messages.append(welcomeMessage)
    }
    
    private func cleanup() {
        // Clear any pending operations
        isLoading = false
        errorMessage = nil
        
        // Optionally limit message history to prevent memory buildup
        if messages.count > 50 {
            messages = Array(messages.suffix(50))
        }
    }
}

struct MessageBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.content)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    
                    Text(formatTime(message.timestamp))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(message.content)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color(.systemGray5))
                        .foregroundColor(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                    
                    Text(formatTime(message.timestamp))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
        }
        .padding(.horizontal)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    ChatbotView()
}
