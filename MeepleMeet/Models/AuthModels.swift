//
//  AuthModels.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 19/11/2026.
//

import Foundation

struct LoginResponse: Decodable, Sendable {
    let token: String
    let user: AuthenticatedUser
}

struct AuthenticatedUser: Decodable, Sendable, Identifiable {
    let id: UUID
    let name: String
    let email: String
}

struct RegisterRequest: Encodable, Sendable {
    let name: String
    let email: String
    let password: String
}
