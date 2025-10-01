//
//  TempView.swift
//  InterVivaF
//
//  Created by Gunjan Haldar on 12/02/25.
//

import SwiftUI

struct TempView: View {

    var subject: SubjectModel
    @State var text: String = ""
    @State var currentUser: AuthDataResultModel?
    @State var token: String?
    @StateObject var vm = SubjectSelectionViewModel()

    var body: some View {
        VStack(alignment: .center) {
            Text("This is the matching station...")
            Text("This might take some time...")
            
            Text("callid: \(vm.callId ?? "--")")
            Text("userid: \(currentUser?.uid ?? "--")")
            Text("token: \(token ?? "--")")
            
            NavigationLink {
                TempCallView(token: token ?? "", userId: currentUser?.uid ?? "", callId: vm.callId ?? "")
            } label: {
                Text("Join Call")
                    .foregroundStyle(.white)
                    .padding()
                    .background(.blue.gradient)
                    .cornerRadius(10)
            }

        }
        .padding()
        .onAppear {
            Task {
                currentUser = try AuthenticationManager.shared.getCurrentUser()
                try await vm.joinOrCreateCall(for: subject, userId: currentUser?.uid ?? "")
                try await loadToken()
            }
        }
    }

    func loadToken() async throws {
        guard let currentUser,
            let url = URL(
                string:
                    "https://generatetoken-pk32org6yq-uc.a.run.app?userId=\(currentUser.uid)"
            )
        else { print("came here!!!!!!!!!!!!")
            return }

        let (data, _) = try await URLSession.shared.data(from: url)
        let decodedData = try JSONDecoder().decode(TokenModel.self, from: data)
        await MainActor.run {
            self.token = decodedData.token
        }
        print("decoded data: \(token ?? "nil")")
    }

}

#Preview {
    TempView(
        subject: SubjectModel(
            id: "fefew",
            subjectName: "fewfwe",
            subjectTopic: "fewfew",
            onlineParticipants: 0
        )
    )
}
