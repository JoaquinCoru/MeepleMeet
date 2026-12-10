//
//  CreateMeetupVM.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 02/12/2026.
//

import Foundation
import Observation

@Observable @MainActor
final class CreateMeetupVM {
    var title = ""
    var game = ""
    var date = Calendar.current.date(byAdding: .day, value: 5, to: .now) ?? .now
    var location = ""
    var capacity = 4

    let capacities = [2, 3, 4, 5, 6]

    private(set) var isSaving = false
    private(set) var errorMessage: String?

    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !game.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !location.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && date > .now
            && capacities.contains(capacity)
    }

    func createMeetup() async -> Bool {
        guard !isSaving, isValid else { return false }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let request = CreateMeetupRequest(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            description: nil,
            startsAt: date,
            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
            capacity: capacity,
            game: game.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        do {
            try await Repository().createMeetup(request)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
