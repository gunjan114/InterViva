//
//  InterVivaFApp.swift
//  InterVivaF
//
//  Created by Gunjan Haldar on 07/01/25.
//

import SwiftUI
import Firebase

@main
struct InterVivaFApp: App {
    
    init() {
        FirebaseApp.configure()
        print("Firebase Configured!!!")
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
