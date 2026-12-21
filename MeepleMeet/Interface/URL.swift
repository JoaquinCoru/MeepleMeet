//
//  URL.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 07/11/2026.
//

import Foundation

private let dev = URL(string: "http://localhost:8080/api/v1")!
private let api = dev

extension URL {
    /// GET /api/v1/games
    static let getGames = api
        .appending(path: "games")

    /// GET /api/v1/games/search?name=...
    static func searchGames(name: String) -> URL {
        var components = URLComponents(url: api.appending(path: "games").appending(path: "search"),
                                       resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "name", value: name)]
        return components.url!
    }

    /// GET /api/v1/meetups
    static let getMeetups = api
        .appending(path: "meetups")

    /// GET /api/v1/meetups/latest
    static let getNextMeetup = api
        .appending(path: "meetups")
        .appending(path: "next")

    /// GET /api/v1/meetups/:meetupID
    static func getMeetup(id: UUID) -> URL {
        api
            .appending(path: "meetups")
            .appending(path: id.uuidString)
    }

    /// POST or DELETE /api/v1/meetups/:meetupID/participants
    static func meetupParticipants(id: UUID) -> URL {
        getMeetup(id: id).appending(path: "participants")
    }

    /// POST /api/v1/meetups/create
    static let createMeetup = api
        .appending(path: "meetups")
        .appending(path: "create")

    /// GET /api/v1/collection
    static let getCollection = api
        .appending(path: "collection")

    /// GET /api/v1/collection/latest
    static let getLatestCollectionGame = getCollection
        .appending(path: "latest")

    /// GET /api/v1/collection/check/:gameID
    static func checkCollection(gameID: UUID) -> URL {
        getCollection.appending(path: "check").appending(path: gameID.uuidString)
    }

    /// POST /api/v1/collection/:gameID
    static func addToCollection(gameID: UUID) -> URL {
        api
            .appending(path: "collection")
            .appending(path: gameID.uuidString)
    }

    /// DELETE /api/v1/collection/:gameID
    static func removeFromCollection(gameID: UUID) -> URL {
        api
            .appending(path: "collection")
            .appending(path: gameID.uuidString)
    }

    /// POST /api/v1/auth/login
    static let login = api
        .appending(path: "auth")
        .appending(path: "login")

    /// GET /api/v1/auth/me
    static let getUser = api
        .appending(path: "auth")
        .appending(path: "me")

    /// POST /api/v1/auth/register
    static let register = api
        .appending(path: "auth")
        .appending(path: "register")
    
    ///GET api/v1/auth/logout
    static let logout = api
        .appending(path: "auth")
        .appending(path: "logout")
}
