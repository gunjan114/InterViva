//
//  AIQuizViewModel.swift
//  InterVivaF
//
//  Created by Gunjan Haldar on 04/04/25.
//

import Foundation
import Combine

struct AIQuiz: Identifiable, Codable {
    var id: String?
    var question: String
    var options: [String]
    var correctAnswer: String
}

@MainActor
class AIQuizViewModel: ObservableObject {
    @Published var quizzes: [AIQuiz] = []
    @Published var isLoading = false
    
    let apiKey = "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"  // Replace with your actual OpenRouter API key
    
    func fetchExercise(topic: String) async -> AIQuiz? {
        isLoading = true
        var rv: AIQuiz? = nil

        let prompt = "Generate a quiz question about \(topic) with 4 options and the correct answer. Format: question, options[], correctAnswer. NOTE:- include the tags like Question: , Options: , Correct Answer: , options should be always followed by the numbers like 1, 2, 3, 4."
        let url = URL(string: "https://openrouter.ai/api/v1/chat/completions")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "openai/gpt-3.5-turbo",
            "messages": [["role": "user", "content": prompt]],
            "max_tokens": 200
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            // Perform the network request using async/await
            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                print("❌ Invalid response")
                isLoading = false
                return rv
            }

            // Print raw response
            if let json = try? JSONSerialization.jsonObject(with: data, options: .mutableContainers) {
                print("✅ Raw Response: \(json)")
            } else {
                print("❌ Failed to parse JSON")
            }

//             Parse and append the quiz
            if let quiz = parseExercise(from: data) {
                quizzes.append(quiz)
                rv = quiz
                isLoading = false
                return rv
            }
            

        } catch {
            print("❌ Error: \(error.localizedDescription)")
        }

        isLoading = false
        return rv
    }

    func parseExercise(from data: Data) -> AIQuiz? {
        do {
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            
            guard let choices = json?["choices"] as? [[String: Any]],
            let message = choices.first?["message"] as? [String: Any],
            let content = message["content"] as? String else {
                print("Failed to extract quiz content")
                return nil
            }
            
            print("Extracted Content: \(content)")
            
            var lines = content.split(separator: "\n")
            
//            print("-------------")
            
            if lines.count < 7 {
                return nil
            }
            
            if lines[6].count == 17 {
                let tempStr = lines[6].last!
                let tempInt: Int = Int(String(tempStr))!
                
                lines[6] = "Correct Answer: \(lines[tempInt + 1])"
                print("corrected Line")
            }
            
            // beautifying string for better checking
            lines[0] = lines[0].dropFirst(10)   // question
            for idx in 2..<lines.count - 1 {    // options
                lines[idx] = lines[idx].dropFirst(3)
            }
            lines[6] = lines[6].dropFirst(19)   // correct answer
            
            for idx in 0..<lines.count {
                print("(\(idx)) -> \(lines[idx])")
            }
            
            return AIQuiz(question: String(lines[0]), options: [String(lines[2]), String(lines[3]), String(lines[4]), String(lines[5])], correctAnswer: String(lines[6]))
            
        } catch {
            print("Error while parsing data: \(error.localizedDescription)")
            return nil
        }
        
        
    }
    
    
    func fetchFlashcard(topic: String) async -> (question: String, answer: String)? {
        isLoading = true
        var flashcard: (question: String, answer: String)? = nil

        let prompt = "Generate a flashcard question related to \(topic) with a single correct answer. Format: Question: <question text> Answer: <answer text>. Keep it concise and educational."

        let url = URL(string: "https://openrouter.ai/api/v1/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "openai/gpt-3.5-turbo",
            "messages": [["role": "user", "content": prompt]],
            "max_tokens": 100
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                print("❌ Invalid response")
                isLoading = false
                return nil
            }

            // Print raw response
            if let json = try? JSONSerialization.jsonObject(with: data, options: .mutableContainers) {
                print("✅ Raw Response: \(json)")
            } else {
                print("❌ Failed to parse JSON")
            }

            // Parse the response into question & answer
            if let parsedFlashcard = parseFlashcard(from: data) {
                flashcard = parsedFlashcard
            }
        } catch {
            print("❌ Error: \(error.localizedDescription)")
        }

        isLoading = false
        return flashcard
    }

    func parseFlashcard(from data: Data) -> (question: String, answer: String)? {
        if let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
           let choices = json["choices"] as? [[String: Any]],
           let content = choices.first?["message"] as? [String: Any],
           let text = content["content"] as? String {

            let lines = text.components(separatedBy: "\n")
            var question = ""
            var answer = ""

            for line in lines {
                if line.lowercased().hasPrefix("question:") {
                    question = line.replacingOccurrences(of: "Question:", with: "").trimmingCharacters(in: .whitespaces)
                } else if line.lowercased().hasPrefix("answer:") {
                    answer = line.replacingOccurrences(of: "Answer:", with: "").trimmingCharacters(in: .whitespaces)
                }
            }

            return question.isEmpty || answer.isEmpty ? nil : (question, answer)
        }
        return nil
    }

}
