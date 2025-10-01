//
//  ChatViewModel.swift
//  InterVivaF
//
//  Created by Gunjan Haldar on 13/04/25.
//

import Foundation
import Combine
import Firebase
import FirebaseFirestore

struct AIChatsModel: Identifiable, Codable {
    var id: String?
    var messageContent: String
    var role: String
    var timestamp: Date
}

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messageArr: [AIChatsModel] = []
    let apiKey = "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"
    let db = Firestore.firestore()
    
    
    func generateResponse(text: String) async {
        let url = URL(string: "https://openrouter.ai/api/v1/chat/completions")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "model": "openai/gpt-3.5-turbo",
            "messages": [["role": "user", "content": text]],
            "max_tokens": 200
        ]
        
        
        do {
            
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                print("❌ Invalid response")
                return
            }
            
            if let json = try? JSONSerialization.jsonObject(with: data, options: .mutableContainers) {
                print("✅ Raw Response: \(json)")
            } else {
                print("❌ Failed to parse JSON")
            }
            
            if let response = parseResponse( data: data ) {
                messageArr.append(
                        AIChatsModel(
                            id: UUID().uuidString,
                            messageContent: response.messageContent,
                            role: response.role,
                            timestamp: response.timestamp
                        )
                )
            }
            
        } catch {
            print("Error while generating response: \(error.localizedDescription)")
        }
    }
    
    
    func parseResponse(data: Data) -> AIChatsModel? {
        
        do {
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            
            guard let choices = json?["choices"] as? [[String: Any]],
            let message = choices.first?["message"] as? [String: Any],
            let content = message["content"] as? String,
            let role = message["role"] as? String else {
                print("Failed to extract quiz content")
                return nil
            }
            
            print(content)
            print(role)
            
            return AIChatsModel(id: UUID().uuidString, messageContent: content, role: role, timestamp: Date())
            
        } catch {
            print("Error while parsing data: \(error.localizedDescription)")
            return nil
        }
    }
    
    func saveAIChatsToHistory() async {
        do {
            let currentUser = try AuthenticationManager.shared.getCurrentUser()
            let id = UUID().uuidString
            let ref = db.collection("users").document(currentUser.uid)
                        .collection("ai_chatbot_history").document(id)
                        
            try await ref.setData([
                "id": id,
                "created_at": Date()
            ], merge: true)
            
            for ele in messageArr {
                let internalChatId = UUID().uuidString
                try await ref.collection("chat_history_arr").document(internalChatId).setData(from: ele, merge: true)
            }
        } catch {
            print("Error while saving the ai chats to the history")
        }
    }
    
    func fetchChatbotHistory(chatId: String) async {
        do {
            let currentUser = try AuthenticationManager.shared.getCurrentUser()
            let ref = db.collection("users").document(currentUser.uid)
                        .collection("ai_chatbot_history").document(chatId)
                        .collection("chat_history_arr")
                        .order(by: "timestamp", descending: false)
            
            let snapshot = try await ref.getDocuments()
            var tempArr: [AIChatsModel] = []
            for document in snapshot.documents {
                tempArr.append(try document.data(as: AIChatsModel.self))
            }
            
            messageArr = tempArr
        } catch {
            print("Error while fetching data")
        }
    }
}
