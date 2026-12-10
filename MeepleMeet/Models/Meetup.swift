//
//  Meetup.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 05/12/2026.
//

import Foundation

/// A meetup returned by `GET /api/v1/meetups`.
struct Meetup: Codable, Hashable, Identifiable, Sendable {
    let id: UUID
    let title: String
    let description: String?
    let startsAt: Date
    let location: String
    let capacity: Int
    let game: String
    let host: MeetupUser
    let participants: [MeetupUser]

    var availablePlaces: Int {
        max(capacity - participants.count, 0)
    }
}

struct MeetupUser: Codable, Hashable, Identifiable, Sendable {
    let id: UUID
    let name: String
    let email: String
}

struct CreateMeetupRequest: Encodable, Sendable {
    let title: String
    let description: String?
    let startsAt: Date
    let location: String
    let capacity: Int
    let game: String
}
