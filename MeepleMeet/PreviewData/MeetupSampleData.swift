//
//  MeetupSampleData.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 09/12/2026.
//

import Foundation
import Mastery26
import SwiftUI

enum MeetupSampleData {
    static let host = MeetupUser(
        id: UUID(),
        name: "Joaquín",
        email: "joaquin@example.com"
    )

    static let meetups: [Meetup] = [
        Meetup(
            id: UUID(),
            title: "Partida de Catan en Getafe",
            description: nil,
            startsAt: date(day: 7, month: 11, hour: 17),
            location: "Getafe · Centro",
            capacity: 4,
            game: "Catan",
            host: host,
            participants: [
                host,
                MeetupUser(id: UUID(), name: "Ana", email: "ana@example.com"),
                MeetupUser(id: UUID(), name: "Luis", email: "luis@example.com")
            ]
        ),
        Meetup(
            id: UUID(),
            title: "Wingspan: tarde entre aves",
            description: nil,
            startsAt: date(day: 12, month: 11, hour: 18),
            location: "Madrid · Atocha",
            capacity: 5,
            game: "Wingspan",
            host: MeetupUser(id: UUID(), name: "Marta", email: "marta@example.com"),
            participants: [
                MeetupUser(id: UUID(), name: "Marta", email: "marta@example.com"),
                MeetupUser(id: UUID(), name: "Pablo", email: "pablo@example.com")
            ]
        ),
        Meetup(
            id: UUID(),
            title: "Azul para principiantes",
            description: nil,
            startsAt: date(day: 14, month: 11, hour: 16, year: 2026),
            location: "Leganés · Centro",
            capacity: 4,
            game: "Azul",
            host: MeetupUser(id: UUID(), name: "Sara", email: "sara@example.com"),
            participants: [
                MeetupUser(id: UUID(), name: "Sara", email: "sara@example.com")
            ]
        )
    ]

    private static func date(day: Int, month: Int, hour: Int, year: Int = 2026) -> Date {
        Calendar(identifier: .gregorian).date(
            from: DateComponents(year: year, month: month, day: day, hour: hour)
        ) ?? .now
    }
}

struct MeetupPreviewModifier: PreviewModifier {
    typealias Context = MeetupPreviewContext

    static func makeSharedContext() async throws -> Context {
        Context(
            meetups: MeetupsVM(meetups: MeetupSampleData.meetups),
            auth: AuthVM(state: .authenticated(AuthenticatedUser(
                id: UUID(),
                name: "Alex Demo",
                email: "alex@example.com"
            )))
        )
    }

    func body(content: Content, context: Context) -> some View {
        content.environment(context.meetups)
            .environment(context.auth)
    }
}

struct MeetupPreviewContext {
    let meetups: MeetupsVM
    let auth: AuthVM
}

extension PreviewTrait where T == Preview.ViewTraits {
    static var meetupSampleData: Self = .modifier(MeetupPreviewModifier())
}
