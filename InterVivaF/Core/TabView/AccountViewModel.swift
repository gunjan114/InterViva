//
//  AccountViewModel.swift
//  InterVivaF
//
//  Created by Gunjan Haldar on 21/04/25.
//

import Foundation
import Firebase
import FirebaseFirestore

@MainActor
class AccountViewModel: ObservableObject {
    @Published var currentUser: DBUser? = nil
    @Published var isLoading: Bool = false
    @Published var coinsCount: Int = 0
    
    func loadCurrentUser() async {
        isLoading = true
        
        do {
            let user = try AuthenticationManager.shared.getCurrentUser()
            
            let snapshot = try await UserManager.shared.userDocument(userId: user.uid).getDocument()
            
            if let data = snapshot.data() {
                let jsonData = try JSONSerialization.data(withJSONObject: data)
                let decodedData = try JSONDecoder().decode(DBUser.self, from: jsonData)
                
                currentUser = decodedData
                coinsCount = currentUser?.coins ?? 0
            }
            
            isLoading = false
        } catch {
            print("Error loading account: \(error.localizedDescription)")
            isLoading = false
        }
    }
    
    
}
