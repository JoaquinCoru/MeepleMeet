//
//  MeetupDetailVM.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 14/12/2026.
//

import Foundation
import Observation

@Observable @MainActor
final class MeetupDetailVM {
    private(set) var meetup: Meetup?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var catalogGame: GameCatalogItem?
    private(set) var isSearchingGame = false
    private(set) var gameSearchError: String?
    private var didSearchGame = false

    init(meetup: Meetup? = nil) {
        self.meetup = meetup
    }

    func loadMeetup(id: UUID) async {
        guard !isLoading, meetup == nil else { return }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            meetup = try await Repository().getMeetup(id: id)
        } catch {
            guard !Task.isCancelled else { return }
            errorMessage = error.localizedDescription
        }
    }

    func loadCatalogGame(named name: String) async {
        guard !didSearchGame, !isSearchingGame else { return }

        isSearchingGame = true
        gameSearchError = nil
        defer { isSearchingGame = false }

        do {
            catalogGame = try await Repository().searchGames(name: name).first
        } catch {
            guard !Task.isCancelled else { return }
            gameSearchError = error.localizedDescription
        }
        didSearchGame = true
    }
}
