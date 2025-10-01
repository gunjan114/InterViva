//
//  VideoCallModel.swift
//  InterVivaF
//
//  Created by Gunjan Haldar on 12/02/25.
//

import Foundation

struct SubjectModel: Identifiable, Codable {
    let id: String
    let subjectName: String
    let subjectTopic: String
    let onlineParticipants: Int
    
    enum CodingKeys: String, CodingKey {
        case id
        case subjectName = "subject_name"
        case subjectTopic = "subject_topic"
        case onlineParticipants = "online_participants"
    }
}

struct CallUserModel {
    let id: String
    let name: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
    }
}

struct CallModel {
    let id: String
    let subjectId: String
    let userIds: [String]
    
    enum CodingKeys: String, CodingKey {
        case id
        case subjectId = "subject_id"
        case userIds = "user_ids"
    }
}

struct TokenModel: Codable {
    let token: String
}
