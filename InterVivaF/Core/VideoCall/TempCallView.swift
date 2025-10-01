//
//  TempCallView.swift
//  InterVivaF
//
//  Created by Gunjan Haldar on 17/03/25.
//

import StreamVideo
import StreamVideoSwiftUI
import SwiftUI

struct TempCallView: View {

    @ObservedObject var viewModel: CallViewModel
    @StateObject var vm = SubjectSelectionViewModel()

    private var client: StreamVideo

    private let apiKey: String = "5gfk7r9jgces"
    @State var token: String = ""
    @State var userId: String = ""
    @State var callId: String = ""

    init(token: String, userId: String, callId: String) {

        self.token = token
        self.userId = userId
        self.callId = callId
        
        let user = User(
            id: userId,
            name: "Martin",  // name and imageURL are used in the UI
            imageURL: .init(
                string:
                    "https://getstream.io/static/2796a305dd07651fcceb4721a94f4505/a3911/martin-mitrevski.webp"
            )
        )
        
        

        // Initialize Stream Video client
        self.client = StreamVideo(
            apiKey: apiKey,
            user: user,
            token: .init(stringLiteral: token)
        )

        self.viewModel = .init()
    }

    var body: some View {
        VStack {
            if viewModel.call != nil {
                CallContainer(
                    viewFactory: DefaultViewFactory.shared, viewModel: viewModel
                )
            } else {
                Text("loading...")
            }
        }.onAppear {
            Task {
                guard viewModel.call == nil else { return }
                viewModel.joinCall(callType: .default, callId: callId)
            }
        }
    }
}

//#Preview {
//    TempCallView()
//}
