//
//  GameDetailVM.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 19/12/2026.
//

import Foundation
import Observation

@Observable @MainActor
final class GameDetailVM {
    private(set) var isInLibrary: Bool?
    private(set) var membershipError: String?
    private let repository: any LibraryRepository

    init(repository: any LibraryRepository = Repository()) {
        self.repository = repository
    }

    func checkMembership(for gameID: UUID) async {
        isInLibrary = nil
        membershipError = nil
        do {
            let result = try await repository.checkIsInLibrary(gameID: gameID)
            guard !Task.isCancelled else { return }
            isInLibrary = result
        } catch {
            guard !Task.isCancelled else { return }
            membershipError = "No se pudo comprobar tu ludoteca. Inténtalo de nuevo."
        }
    }

    func updateMembership(_ isInLibrary: Bool) {
        self.isInLibrary = isInLibrary
        membershipError = nil
    }
}
