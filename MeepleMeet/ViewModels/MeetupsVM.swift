//
//  MeetupsVM.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 09/12/2026.
//

import Foundation
import Mastery26
import Observation

@Observable @MainActor
final class MeetupsVM {
    private(set) var state: DataState<[Meetup]>
    private(set) var latestJoinedMeetupState: DataState<Meetup?> = .idle
    private var latestJoinedUserID: UUID?
    private var isRefreshingMeetups = false

    var nextMeetup: Meetup? {
        guard case .loaded(let meetup) = latestJoinedMeetupState else { return nil }
        return meetup
    }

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

    func loadLatestJoinedMeetup(for userID: UUID?) async {
        await updateLatestJoinedMeetup(for: userID, refresh: false)
    }

    func refreshNextMeetup(for userID: UUID) async {
        await updateLatestJoinedMeetup(for: userID, refresh: true)
    }

    private func updateLatestJoinedMeetup(for userID: UUID?, refresh: Bool) async {
        if latestJoinedUserID != userID {
            latestJoinedUserID = userID
            latestJoinedMeetupState = .idle
        }
        guard let userID else { return }
        let previousState = latestJoinedMeetupState
        switch latestJoinedMeetupState {
        case .idle, .failed:
            latestJoinedMeetupState = .loading
        case .loaded where refresh:
            break
        case .loading, .loaded:
            return
        }

        do {
            let meetup = try await Repository().getLatestJoinedMeetup()
            guard latestJoinedUserID == userID else { return }
            latestJoinedMeetupState = Task.isCancelled ? .idle : .loaded(meetup)
        } catch {
            guard latestJoinedUserID == userID else { return }
            if Task.isCancelled {
                latestJoinedMeetupState = .idle
            } else if case NetworkError.status(404) = error {
                latestJoinedMeetupState = .loaded(nil)
            } else if case .loaded = previousState {
                latestJoinedMeetupState = previousState
            } else {
                latestJoinedMeetupState = .failed(error.localizedDescription)
            }
        }
    }

    func refreshMeetups() async {
        guard !isRefreshingMeetups else { return }
        if case .loading = state { return }
        isRefreshingMeetups = true
        defer { isRefreshingMeetups = false }
        let previousState = state
        if case .loaded = state {} else {
            state = .loading
        }
        do {
            state = .loaded(try await Repository().getMeetups())
        } catch {
            if case .loaded = previousState {
                state = previousState
            } else {
                state = Task.isCancelled ? previousState : .failed(error.localizedDescription)
            }
        }
    }
}
