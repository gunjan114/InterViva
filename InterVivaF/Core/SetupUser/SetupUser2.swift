//
//  SetupUser2.swift
//  InterVivaF
//
//  Created by Gunjan Haldar on 08/01/25.
//

import SwiftUI

struct SetupUser2: View {
    
    @Binding var showSignUpSignInView : Bool
    @State var age : Int = 18
    @State var currentUser : AuthDataResultModel? = nil
    @State var navigateToNextPage : Bool = false
    
    var body: some View {
        VStack {
            
            Spacer()
            
            Group {
                Text("How old are you?")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding(.bottom, 1)

                Text("This helps us tailor your study plan.")
                    .font(.callout)
                    .fontWeight(.light)
                    .foregroundStyle(.black.opacity(0.6))
                    .padding(.bottom, 90)
                    .padding(.horizontal, 5)
            }
            .multilineTextAlignment(.center)
            
            Picker("Select your age", selection: $age) {
                ForEach(16..<101) { age in
                    Text("\(age)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundStyle(.green)
                        .tag(age)
                }
            }
            .pickerStyle(.inline)
            .scaleEffect(2)
            
            Spacer()
            
            VStack {
                Button {
                    if let currentUser {
                        Task {
                            do {
                                try await UserManager.shared.userDocument(userId: currentUser.uid).setData([
                                    "age" : age
                                ], merge: true)
                                navigateToNextPage = true
                            } catch {
                                print(error.localizedDescription)
                            }
                        }
                    }
                } label: {
                    Text("Continue")
                        .padding(.horizontal, 140)
                        .padding(.vertical)
                        .background(.green)
                        .foregroundStyle(.white)
                        .font(.headline)
                        .cornerRadius(40)
                }
                
                NavigationLink(destination: SetupUser3(showSignUpSignInView: $showSignUpSignInView), isActive: $navigateToNextPage) {
                    EmptyView()
                }
            }

        }
        .onAppear() {
            Task {
                let getCurrentUser = try AuthenticationManager.shared.getCurrentUser()
                currentUser = getCurrentUser
            }
        }
    }
}

#Preview {
    SetupUser2(showSignUpSignInView: .constant(false))
}
