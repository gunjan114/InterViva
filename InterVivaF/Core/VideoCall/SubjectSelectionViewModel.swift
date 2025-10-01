//
//  SubjectSelectionViewModel.swift
//  InterVivaF
//
//  Created by Gunjan Haldar on 12/02/25.
//

import Foundation
import FirebaseFirestore

@MainActor
class SubjectSelectionViewModel: ObservableObject {
    @Published var subjects: [SubjectModel] = []
    @Published var selectedSubjects: SubjectModel?
    @Published var isLoading: Bool = false
    @Published var callId: String?
    
    
    func loadSubjects() async throws {
        let snapshot = try await Firestore.firestore().collection("all_subjects").getDocuments()
        
        var results: [SubjectModel] = []
        
        for document in snapshot.documents {
            if let doc = try? document.data(as: SubjectModel.self) {
                results.append(doc)
            }
        }
    
        DispatchQueue.main.async {
            self.subjects = results
        }
        
    }
    
    func joinOrCreateCall(for subject: SubjectModel, userId: String) async throws {
        isLoading = true
        
        do {
            if let existingCall = try await VideoCallService.shared.fetchActiveCall(for: subject.id) {
                
                try await VideoCallService.shared.joinCall(call: existingCall, userId: userId)
                
                if existingCall.userIds.count + 1 == 2 {
                    try await VideoCallService.shared.deleteCall(callId: existingCall.id)
                }
                
                self.callId = existingCall.id
                
            } else {
                
                let newCallId = try await VideoCallService.shared.createCall(for: subject.id, userId: userId)
                
                self.callId = newCallId
                
            }
        } catch {
            print("Error while joining or creating call \(error.localizedDescription)")
        }
        
        isLoading = false
    }
}
