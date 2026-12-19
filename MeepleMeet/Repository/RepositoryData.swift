//
//  RepositoryData.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 07/11/2026.
//

import Foundation
import Mastery26

struct LibraryMembership: Decodable, Sendable {
    let isInLibrary: Bool
}

struct Repository: RepositoryData {
    @Keychain(key: "jwt") private var token
    var jwtToken: Data? { token }
    let delegate: (any URLSessionTaskDelegate)? = nil

    nonisolated init() {}
}

@APIActor
protocol LibraryRepository: Sendable {
    func getCollection() async throws -> [GameCatalogItem]
    func getLatestCollectionGame() async throws -> GameCatalogItem
    func checkIsInLibrary(gameID: UUID) async throws -> Bool
    func addToCollection(gameID: UUID) async throws
    func removeFromCollection(gameID: UUID) async throws
}

extension Repository: LibraryRepository {}

protocol RepositoryData: NetworkInteractor, Sendable {
    var jwtToken: Data? { get }
    func getGames() async throws -> [GameCatalogItem]
    func searchGames(name: String) async throws -> [GameCatalogItem]
    func getMeetups() async throws -> [Meetup]
    func getLatestJoinedMeetup() async throws -> Meetup
    func getMeetup(id: UUID) async throws -> Meetup
    func createMeetup(_ request: CreateMeetupRequest) async throws
    func addParticipant(meetupID: UUID) async throws
    func removeParticipant(meetupID: UUID) async throws
    func deleteMeetup(id: UUID) async throws
    func getCollection() async throws -> [GameCatalogItem]
    func addToCollection(gameID: UUID) async throws
    func removeFromCollection(gameID: UUID) async throws
}

extension RepositoryData {
    func getGames() async throws -> [GameCatalogItem] {
        try await getJSON(
            .request(url: .getGames),
            type: [GameCatalogItem].self
        )
    }

    func searchGames(name: String) async throws -> [GameCatalogItem] {
        try await getJSON(
            .request(url: .searchGames(name: name)),
            type: [GameCatalogItem].self
        )
    }

    func getMeetups() async throws -> [Meetup] {
        try await getJSON(
            .request(url: .getMeetups, token: jwt),
            type: [Meetup].self
        )
    }

    func getMeetup(id: UUID) async throws -> Meetup {
        try await getJSON(
            .request(url: .getMeetup(id: id), token: jwt),
            type: Meetup.self
        )
    }

    func getLatestJoinedMeetup() async throws -> Meetup {
        try await getJSON(
            .request(url: .getNextMeetup, token: jwt),
            type: Meetup.self
        )
    }

    func createMeetup(_ request: CreateMeetupRequest) async throws {
        try await getStatus(
            .request(.post, url: .createMeetup, body: request, token: jwt),
            status: 201
        )
    }

    func addParticipant(meetupID: UUID) async throws {
        try await getStatus(
            .request(.post, url: .meetupParticipants(id: meetupID), token: jwt),
            status: 201
        )
    }

    func removeParticipant(meetupID: UUID) async throws {
        try await getStatus(
            .request(.delete, url: .meetupParticipants(id: meetupID), token: jwt),
            status: 204
        )
    }

    func deleteMeetup(id: UUID) async throws {
        try await getStatus(
            .request(.delete, url: .getMeetup(id: id), token: jwt),
            status: 204
        )
    }

    func getCollection() async throws -> [GameCatalogItem] {
        try await getJSON(
            .request(url: .getCollection, token: jwt),
            type: [GameCatalogItem].self
        )
    }

    func getLatestCollectionGame() async throws -> GameCatalogItem {
        try await getJSON(
            .request(url: .getLatestCollectionGame, token: jwt),
            type: GameCatalogItem.self
        )
    }

    func checkIsInLibrary(gameID: UUID) async throws -> Bool {
        let membership = try await getJSON(
            .request(url: .checkCollection(gameID: gameID), token: jwt),
            type: LibraryMembership.self
        )
        return membership.isInLibrary
    }

    func addToCollection(gameID: UUID) async throws {
        try await getStatus(
            .request(.post, url: .addToCollection(gameID: gameID), token: jwt),
            status: 201
        )
    }

    func removeFromCollection(gameID: UUID) async throws {
        try await getStatus(
            .request(.delete, url: .removeFromCollection(gameID: gameID), token: jwt),
            status: 204
        )
    }

    var jwt: String? {
        get async {
            var security = Security()
            guard let tokenData = jwtToken,
                  let token = String(data: tokenData, encoding: .utf8) else { return nil }
            do {
                try await security.validateJWT(jwt: token)
            } catch JWTError.tokenExpired {
                return nil
            } catch {
                print(error)
            }
            return token
        }
    }
}
