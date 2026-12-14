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
}
