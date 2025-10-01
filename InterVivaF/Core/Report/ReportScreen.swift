//
//  ReportScreen.swift
//  InterVivaF
//
//  Created by Gunjan Haldar on 27/03/25.
//

import SwiftUI

struct ReportScreen: View {

    @State var selectedTitle: String = ""
    @State var reportTitleArr: [String] = [
        "Inappropriate Content",
        "Copyright Infringment",
        "Incorrect Information",
        "Span or Advertising",
        "Plagiarism",
        "Hate Speech or Harassment",
        "Privacy Violation",
        "Obsolete or Outdated Content",
        "Tecchnical Issues",
        "Explicit or Adult Content",
        "Other",
    ]

    var body: some View {
        VStack {
            VStack(alignment: .leading, spacing: 30) {

                HStack {
                    Spacer()

                    Text("Report")
                        .font(.title3)
                        .fontWeight(.semibold)

                    Spacer()
                }
                .overlay(
                    Image(systemName: "xmark")
                        .font(.title2)
                    
                    , alignment: .leading
                )

                Text("Why are you reporting this?")

                ForEach(0..<reportTitleArr.count) { idx in
                    reportLine(title: reportTitleArr[idx])
                        .onTapGesture {
                            selectedTitle = reportTitleArr[idx]
                        }
                }
                .padding(.leading, 5)

            }
            .padding(.horizontal)

            Divider()

            HStack {
                Button {

                } label: {
                    Text("Cancel")
                        .fontWeight(.medium)
                        .padding(.vertical)
                        .padding(.horizontal)
                        .padding(.horizontal)
                        .padding(.horizontal)
                        .background(.blue.opacity(0.1), in: Capsule())
                }

                Spacer()

                Button {

                } label: {
                    Text("Report")
                        .foregroundStyle(.white)
                        .fontWeight(.medium)
                        .padding(.vertical)
                        .padding(.horizontal)
                        .padding(.horizontal)
                        .padding(.horizontal)
                        .background(.blue, in: Capsule())
                }

            }
            .padding(.horizontal, 30)
            .offset(y: 10)
        }
    }

    func reportLine(title: String) -> some View {
        HStack(spacing: 10) {
            ZStack {
                Image(systemName: "circle")
                    .foregroundStyle(.cyan)
                    .font(.title2)
                    .fontWeight(.medium)
                
                Image(systemName: "circle.fill")
                    .foregroundStyle(.cyan)
                    .font(.caption)
                    .fontWeight(.medium)
                    .opacity(selectedTitle == title ? 1 : 0)
            }

            Text(title)
        }
    }
}

#Preview {
    ReportScreen()
}
