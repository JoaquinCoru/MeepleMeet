//
//  GamesSampleData.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 31/10/2026.
//

import Foundation
import Mastery26
import SwiftData
import SwiftUI

@APIActor
private struct PreviewLibraryRepository: LibraryRepository {
    nonisolated init() {}

    func getCollection() async throws -> [GameCatalogItem] {
        GamesSampleData.libraryGames
    }

    func getLatestCollectionGame() async throws -> GameCatalogItem {
        guard let game = GamesSampleData.libraryGames.last else { throw NetworkError.status(404) }
        return game
    }

    func checkIsInLibrary(gameID: UUID) async throws -> Bool {
        GamesSampleData.libraryGames.contains { $0.id == gameID }
    }

    func addToCollection(gameID: UUID) async throws {}
    func removeFromCollection(gameID: UUID) async throws {}
}

enum GamesSampleData {
    static let games: [GameCatalogItem] = [
        GameCatalogItem(
            id: UUID(),
            title: "Catan",
            category: "Estrategia",
            minPlayers: 3,
            maxPlayers: 4,
            minDurationMinutes: 60,
            maxDurationMinutes: 90,
            ownerCount: 3,
            placeholderEmoji: "🏝️"
        ),
        GameCatalogItem(
            id: UUID(),
            title: "Wingspan",
            category: "Familiar",
            minPlayers: 1,
            maxPlayers: 5,
            minDurationMinutes: 40,
            maxDurationMinutes: 70,
            ownerCount: 2,
            placeholderEmoji: "🐦"
        ),
        GameCatalogItem(
            id: UUID(),
            title: "Azul",
            category: "Abstracto",
            minPlayers: 2,
            maxPlayers: 4,
            minDurationMinutes: 30,
            maxDurationMinutes: 45,
            ownerCount: 2,
            placeholderEmoji: "🔷"
        ),
        GameCatalogItem(
            id: UUID(),
            title: "Ark Nova",
            category: "Estrategia",
            minPlayers: 1,
            maxPlayers: 4,
            minDurationMinutes: 90,
            maxDurationMinutes: 150,
            ownerCount: 3,
            placeholderEmoji: "🦁"
        ),
        GameCatalogItem(
            id: UUID(),
            title: "Dixit",
            category: "Familiar",
            minPlayers: 3,
            maxPlayers: 8,
            durationMinutes: 30,
            ownerCount: 2,
            placeholderEmoji: "🎨"
        ),
        GameCatalogItem(
            id: UUID(),
            title: "La Tripulación",
            category: "Cooperativo",
            minPlayers: 2,
            maxPlayers: 5,
            durationMinutes: 20,
            ownerCount: 2,
            placeholderEmoji: "🚀"
        )
    ]

    static var libraryGames: [GameCatalogItem] {
       Array(games.prefix(3))
    }
}

struct GamesPreviewModifier: PreviewModifier {
    typealias Context = GamesPreviewContext

    static func makeSharedContext() async throws -> Context {
        let container = try ModelContainer(
            for: LibraryGame.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let actor = LibraryActor(modelContainer: container)
        await actor.useRepository(PreviewLibraryRepository())
        let user = AuthenticatedUser(id: UUID(), name: "Alex Demo", email: "alex@example.com")
        try await actor.setSession(userID: user.id)
        let context = try await MainActor.run {
            for game in GamesSampleData.libraryGames {
                container.mainContext.insert(LibraryGame(from: game, userID: user.id))
            }
            try container.mainContext.save()
            let library = LibraryVM()
            return Context(
                games: GamesVM(games: GamesSampleData.games),
                library: library,
                auth: AuthVM(state: .authenticated(user)),
                container: container,
                actor: actor
            )
        }
        await context.library.loadLibraryGames {}
        return context
    }

    func body(content: Content, context: Context) -> some View {
        content
            .modelContainer(context.container)
            .environment(\.libraryActor, context.actor)
            .environment(context.games)
            .environment(context.library)
            .environment(context.auth)
    }
}

struct GamesPreviewContext {
    let games: GamesVM
    let library: LibraryVM
    let auth: AuthVM
    let container: ModelContainer
    let actor: LibraryActor
}

extension PreviewTrait where T == Preview.ViewTraits {
    static var gamesSampleData: Self = .modifier(GamesPreviewModifier())
}

