//
//  MeetupsVM.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 09/12/2026.
//

import Observation

@Observable @MainActor
final class MeetupsVM {
    private(set) var state: DataState<[Meetup]>

    init(meetups: [Meetup]? = nil) {
        if let meetups {
            state = .loaded(meetups)
        } else {
            state = .idle
        }
    }

    func loadMeetups() async {
        switch state {
        case .idle, .failed(_):
            state = .loading
        case .loading, .loaded(_):
            return
        }

        do {
            state = .loaded(try await Repository().getMeetups())
        } catch {
            state = Task.isCancelled ? .idle : .failed(error.localizedDescription)
        }
    }

    func refreshMeetups() async {
        let previousState = state
        state = .loading
        do {
            state = .loaded(try await Repository().getMeetups())
        } catch {
            state = Task.isCancelled ? previousState : .failed(error.localizedDescription)
        }
    }
}
