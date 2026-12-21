//
//  LibraryVM.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 26/11/2026.
//

import Foundation
import Mastery26
import Observation

enum LibraryOperation: Equatable {
    case add
    case remove
}

enum LibraryActionResult: Equatable {
    case confirmationRequested
    case succeeded
    case failed
    case sessionExpired
}

enum LibraryActionState: Equatable {
    case idle
    case adding(UUID)
    case confirmingRemoval(GameCatalogItem)
    case removing(UUID)
    case failed(gameID: UUID, operation: LibraryOperation, message: String)
}

enum LibraryButtonState: Equatable {
    case adding
    case removing
    case inLibrary
    case available

    var isEmphasized: Bool {
        switch self {
        case .adding, .removing, .inLibrary: return true
        case .available: return false
        }
    }
}

@Observable @MainActor
final class LibraryVM {
    private(set) var state: DataState<Void> = .idle
    private(set) var latestGameState: DataState<GameCatalogItem?> = .idle
    private(set) var actionState: LibraryActionState = .idle
    var isShowingActionAlert: Bool {
        get {
            switch actionState {
            case .confirmingRemoval, .failed: true
            case .idle, .adding, .removing: false
            }
        }
        set {
            guard !newValue else { return }
            switch actionState {
            case .confirmingRemoval: cancelRemovalConfirmation()
            case .failed: dismissActionError()
            case .idle, .adding, .removing: break
            }
        }
    }

    var actionAlertTitle: String {
        switch actionState {
        case .confirmingRemoval: "¿Quitar juego de tu ludoteca?"
        case .failed: "No se pudo actualizar tu ludoteca"
        case .idle, .adding, .removing: "Mi ludoteca"
        }
    }

    var pendingRemovalGame: GameCatalogItem? {
        guard case .confirmingRemoval(let game) = actionState else { return nil }
        return game
    }

    var actionErrorMessage: String? {
        guard case .failed(_, _, let message) = actionState else { return nil }
        return message
    }

    var canStartAction: Bool {
        guard case .idle = actionState else { return false }
        switch state {
        case .idle, .loading: return false
        case .loaded, .failed: return true
        }
    }

    func reset() {
        state = .idle
        latestGameState = .idle
        actionState = .idle
    }

    func showLoadError(_ error: any Error) {
        state = .failed(error.localizedDescription)
    }

    func loadLibraryGames(_ load: () async throws -> Void) async {
        if case .loading = state { return }
        state = .loading
        do {
            try await load()
            guard !Task.isCancelled else { return }
            state = .loaded(())
        } catch {
            guard !Task.isCancelled else { return }
            showLoadError(error)
        }
    }

    func loadLatestGame(_ load: () async throws -> GameCatalogItem) async {
        switch latestGameState {
        case .idle, .failed: break
        case .loading, .loaded: return
        }
        latestGameState = .loading
        do {
            let game = try await load()
            guard !Task.isCancelled, case .loading = latestGameState else { return }
            latestGameState = .loaded(game)
        } catch NetworkError.status(404) {
            guard !Task.isCancelled, case .loading = latestGameState else { return }
            latestGameState = .loaded(nil)
        } catch {
            guard !Task.isCancelled, case .loading = latestGameState else { return }
            latestGameState = .failed(error.localizedDescription)
        }
    }

    func buttonState(for gameID: UUID, isInLibrary: Bool) -> LibraryButtonState {
        if case .adding(let id) = actionState, id == gameID { return .adding }
        if case .removing(let id) = actionState, id == gameID { return .removing }
        return isInLibrary ? .inLibrary : .available
    }

    func performLibraryAction(
        for game: GameCatalogItem,
        isInLibrary: Bool,
        add: () async throws -> Bool
    ) async -> LibraryActionResult {
        guard canStartAction else { return .failed }
        if isInLibrary {
            requestRemovalConfirmation(for: game)
            return .confirmationRequested
        }
        actionState = .adding(game.id)
        do {
            let newlyAdded = try await add()
            guard case .adding(let id) = actionState, id == game.id else { return .failed }
            if newlyAdded { latestGameState = .loaded(game) }
            actionState = .idle
            return .succeeded
        } catch {
            guard case .adding(let id) = actionState, id == game.id else { return .failed }
            return actionFailure(error, gameID: game.id, operation: .add)
        }
    }

    func requestRemovalConfirmation(for game: GameCatalogItem) {
        guard canStartAction else { return }
        actionState = .confirmingRemoval(game)
    }

    func cancelRemovalConfirmation() {
        guard case .confirmingRemoval = actionState else { return }
        actionState = .idle
    }

    func beginRemoval() -> GameCatalogItem? {
        guard case .confirmingRemoval(let game) = actionState else { return nil }
        actionState = .removing(game.id)
        return game
    }

    func confirmRemoval(_ game: GameCatalogItem, remove: () async throws -> Void) async -> LibraryActionResult {
        guard case .removing(let id) = actionState, id == game.id else { return .failed }
        do {
            try await remove()
            guard case .removing(let id) = actionState, id == game.id else { return .failed }
            actionState = .idle
            if case .loaded(let latest) = latestGameState, latest?.id != game.id {
                return .succeeded
            }
            latestGameState = .idle
            return .succeeded
        } catch {
            guard case .removing(let id) = actionState, id == game.id else { return .failed }
            return actionFailure(error, gameID: game.id, operation: .remove)
        }
    }

    func dismissActionError() {
        guard case .failed = actionState else { return }
        actionState = .idle
    }

    private func actionFailure(_ error: any Error, gameID: UUID, operation: LibraryOperation) -> LibraryActionResult {
        if case NetworkError.status(401) = error {
            let action = operation == .add ? "añadir" : "quitar"
            actionState = .failed(
                gameID: gameID,
                operation: operation,
                message: "Tu sesión ha caducado. Inicia sesión de nuevo para \(action) este juego."
            )
            return .sessionExpired
        }
        let action = operation == .add ? "añadir" : "quitar"
        actionState = .failed(
            gameID: gameID,
            operation: operation,
            message: "No se pudo \(action) el juego. Inténtalo de nuevo."
        )
        return .failed
    }
}
