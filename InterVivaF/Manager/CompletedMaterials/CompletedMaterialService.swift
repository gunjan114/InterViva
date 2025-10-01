//
//  CompletedMaterialService.swift
//  InterVivaF
//
//  Created by Gunjan Haldar on 09/05/25.
//

import Foundation
import Firebase
import FirebaseFirestore

@MainActor
class CompletedMaterialService {
    static let shared = CompletedMaterialService()
    let db = Firestore.firestore()
    
    func addMaterialToTheCompletedList(StudySetId: String, materialId: String) async {
        do {
            let currentUser = try AuthenticationManager.shared.getCurrentUser()
            let ref = db.collection("users").document(currentUser.uid)
                .collection("recent_study_set").document(StudySetId)
            
            try await ref.setData([
                "completed_materials_ids": FieldValue.arrayUnion([materialId])
            ], merge: true)
            
        } catch {
            print("Error while adding materials: \(error.localizedDescription)")
        }
    }
    
    func isMaterialAlreadyCompleted(StudySetId: String, materialId: String) async -> Bool {
        do {
            let currentUser = try AuthenticationManager.shared.getCurrentUser()
            let ref = db.collection("users").document(currentUser.uid)
                .collection("recent_study_set").document(StudySetId)
            
            let data = try await ref.getDocument(as: StudySetModel.self)
            
            let completedData = data.completedMaterialsIds
            
            if completedData.contains(materialId) {
                return true
            } else {
                return false
            }
        } catch {
            print("Error :\(error.localizedDescription)")
            return false
        }
    }
}
