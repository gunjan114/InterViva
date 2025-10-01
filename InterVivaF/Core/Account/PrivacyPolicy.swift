//
//  PrivacyPolicy.swift
//  InterVivaF
//
//  Created by Gunjan Haldar on 15/01/25.
//

import SwiftUI

struct Policy: Hashable {
    var header: String = ""
    var description: String = ""
}

struct PrivacyPolicy: View {
    
    @State var policyArr: [Policy] = [
        
        Policy(
            header: "1. Information We Collect",
            description: "We may collect the following types of information:\n\na. Personal Information:\n- Name\n- Email address\n- Phone number (optional)\n- Profile details (e.g., skills, interests, or preferences)\n\nb. Usage Data:\n- App activity (e.g., quizzes completed, mock interviews taken)\n- Log data (e.g., IP address, device type, app version, and usage time)\n\nc. Optional Data:\n- Resume or portfolio uploads for mock interviews or contests\n- Feedback provided in surveys or reviews"
        ),
        
        Policy(
            header: "2. How We Use Your Information",
            description: "We use your information to:\n- Provide and improve our Services (e.g., mock interviews, quizzes, and contests)\n- Personalize content and recommendations\n- Communicate updates, offers, and promotions\n- Analyze usage trends and improve app performance\n- Ensure the security and integrity of the app"
        ),
        
        Policy(
            header: "3. Sharing Your Information",
            description: "We do not sell your personal information. However, we may share your data in the following cases:\n- Service Providers: With third-party vendors to support app functionality (e.g., analytics, cloud storage).\n- Legal Requirements: If required by law or to protect our legal rights.\n- Business Transfers: In the event of a merger, sale, or acquisition."
        ),
        
        Policy(
            header: "4. Data Retention",
            description: "We retain your information for as long as necessary to provide our Services or as required by applicable law. You may request deletion of your data by contacting us."
        ),
        
        Policy(
            header: "5. Security",
            description: "We implement appropriate technical and organizational measures to protect your information. However, no system is completely secure, and we cannot guarantee absolute data security."
        ),
        
        Policy(
            header: "6. Your Rights",
            description: "You have the following rights concerning your personal data:\n- Access and Correction: Request access to or correction of your personal data.\n- Data Deletion: Request deletion of your data.\n- Opt-Out: Unsubscribe from marketing communications.\n\nTo exercise your rights, please contact us at [Insert Contact Email]."
        ),
        
        Policy(
            header: "7. Children’s Privacy",
            description: "Our Services are not intended for children under the age of 13. We do not knowingly collect personal information from children."
        ),
        
        Policy(
            header: "8. Changes to This Privacy Policy",
            description: "We may update this Privacy Policy from time to time. Any changes will be effective when we post the revised policy in the app. We encourage you to review this page periodically."
        ),
        
        Policy(
            header: "9. Contact Us",
            description: "If you have any questions or concerns about this Privacy Policy, please contact us at:\n\n[App Name]\nEmail: [Insert Contact Email]\nPhone: [Insert Contact Number] (optional)\nAddress: [Insert Physical Address] (if required)"
        )
    ]

    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading) {
                Text("Effective Date: January 15 2025")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("InterViva (“we,” “our,” or “us”) values your privacy and is committed to protecting your personal data. This Privacy Policy explains how we collect, use, and share information about you when you use our app, website, or other services (collectively, the \"Services\"). By using our Services, you agree to the terms of this Privacy Policy.")
                
                Divider()
                    .padding(.bottom, 30)
                
                ForEach(policyArr, id: \.self) { policy in
                    VStack(alignment: .leading) {
                        Text(policy.header)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .padding(.bottom, 10)
                        
                        Text(policy.description)
                        
                        Divider()
                            .opacity(policy == policyArr.last ? 0 : 1)
                        
                            .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("Privacy Policy")
        }
        .padding(.horizontal)
    }
}

#Preview {
    NavigationStack {
        PrivacyPolicy()
    }
}
