//
//  MeetupDetailVM.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 14/12/2026.
//

import Foundation
import Observation

enum ParticipationAction {
    case join
    case leave
    case delete

    var title: String {
        switch self {
        case .join: "Apuntarme a la partida"
        case .leave: "Desapuntarme de la partida"
        case .delete: "Eliminar partida"
        }
    }
}

enum ParticipationResult {
    case succeeded
    case failed(String)
}

enum MeetupDetailAlert {
    case confirmDeletion
    case gameError(title: String, message: String)

    var title: String {
        switch self {
        case .confirmDeletion: "Eliminar partida"
        case .gameError(let title, _): title
        }
    }

    var message: String {
        switch self {
        case .confirmDeletion: "¿Quieres eliminar esta quedada? Esta acción no se puede deshacer."
        case .gameError(_, let message): message
        }
    }
}

@Observable @MainActor
final class MeetupDetailVM {
    private(set) var meetup: Meetup?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var catalogGame: GameCatalogItem?
    private(set) var isSearchingGame = false
    private(set) var gameSearchError: String?
    private(set) var isPerformingParticipationAction = false
    private(set) var participationError: String?
    var selectedGame: GameCatalogItem?
    private(set) var alert: MeetupDetailAlert?
    private var updatedParticipation: (userID: UUID, isParticipating: Bool)?
    private var didSearchGame = false

    var isShowingAlert: Bool {
        get { alert != nil }
        set {
            if !newValue { alert = nil }
        }
    }

    init(meetup: Meetup? = nil) {
        self.meetup = meetup
    }

    func participationAction(for user: AuthenticatedUser) -> ParticipationAction? {
        guard let meetup else { return nil }
        if user.id == meetup.host.id { return .delete }
        if let updatedParticipation, updatedParticipation.userID == user.id {
            return updatedParticipation.isParticipating ? .leave : .join
        }
        if meetup.participants.contains(where: { $0.id == user.id }) { return .leave }
        return .join
    }

    func requestDeletionConfirmation() {
        guard !isPerformingParticipationAction else { return }
        alert = .confirmDeletion
    }

    func openGameDetails(for name: String) {
        if let catalogGame {
            selectedGame = catalogGame
        } else if let gameSearchError {
            alert = .gameError(
                title: "No se pudo buscar el juego",
                message: "\(gameSearchError) Inténtalo de nuevo más tarde."
            )
        } else {
            alert = .gameError(
                title: "Juego no disponible",
                message: "No encontramos información de \(name) en el catálogo."
            )
        }
    }

    func performParticipationAction(
        _ action: ParticipationAction,
        user: AuthenticatedUser,
        meetupsViewModel: MeetupsVM
    ) async -> ParticipationResult {
        guard let meetup, !isPerformingParticipationAction,
              participationAction(for: user) == action else {
            let message = "El estado de la quedada ha cambiado. Inténtalo de nuevo."
            participationError = message
            return .failed(message)
        }
        isPerformingParticipationAction = true
        participationError = nil
        defer {
            isPerformingParticipationAction = false
        }

        do {
            let repository = Repository()
            switch action {
            case .join:
                try await repository.addParticipant(meetupID: meetup.id)
                updatedParticipation = (user.id, true)
            case .leave:
                try await repository.removeParticipant(meetupID: meetup.id)
                updatedParticipation = (user.id, false)
            case .delete:
                try await repository.deleteMeetup(id: meetup.id)
            }
            if action != .delete {
                do {
                    self.meetup = try await repository.getMeetup(id: meetup.id)
                } catch {
                    participationError = "La acción se completó, pero no se pudo actualizar la lista de participantes. \(error.localizedDescription)"
                }
            }
            await meetupsViewModel.refreshMeetups()
            await meetupsViewModel.refreshNextMeetup(for: user.id)
            return .succeeded
        } catch {
            let message = "No se pudo completar la acción. \(error.localizedDescription)"
            participationError = message
            return .failed(message)
        }
    }

    func loadMeetup(id: UUID) async {
        guard !isLoading, meetup == nil else { return }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            meetup = try await Repository().getMeetup(id: id)
        } catch {
            errorMessage = Task.isCancelled ? "La carga se ha cancelado. Inténtalo de nuevo." : error.localizedDescription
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
