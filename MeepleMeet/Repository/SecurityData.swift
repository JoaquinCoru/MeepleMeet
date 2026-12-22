//
//  SecurityData.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 26/11/2026.
//

import Foundation
import Mastery26

struct Security: SecurityData {
    @Keychain(key: "jwt") private var storedToken

    var authToken: Data? {
        get { storedToken }
        nonmutating set { storedToken = newValue }
    }

    let delegate: (any URLSessionTaskDelegate)? = nil

    nonisolated init() {}
}

protocol SecurityData: NetworkInteractor, Sendable {
    var authToken: Data? { get set }

    mutating func login(email: String, password: String) async throws -> LoginResponse
    func register(name: String, email: String, password: String) async throws
    mutating func validateJWT(jwt: String) async throws
    func getUser(jwt: String) async throws -> AuthenticatedUser
    mutating func logout() async throws
}

extension SecurityData {
    var key: String? {
        let OBF: [UInt8] = [0x7B-0x08,0x9A-0x2F,0x4F-0x22,0x6E-0x0C,0x31+0x03,0xBE-0x5A,0x4C-0x16,0xC3-0x50,0x44-0x0F,0x20+0x42,0x43-0x10,0x11+0x57,0x5D+0x07,0xA7-0x41,0x5F-0x29,0x22+0x42,0x40+0x2A,0xCC-0x66,0x5A-0x23,0x33+0x00,0x44-0x0C,0xBF-0x59,0x64+0x00,0x75-0x0B,0x32+0x41,0x2C+0x3B,0x6A-0x02,0x2A+0x3A,0x23+0x13,0x52-0x1F,0x4F-0x17,0xD9-0x67,0x98-0x2E,0x82-0x1C,0x7D-0x15,0x6D-0x09,0x07+0x6E,0x67+0x12,0x3A+0x2D,0x28+0x40,0x8B-0x43,0x41+0x06,0x4A+0x0F,0x7B-0x33,0x4B-0x14,0x00+0x67,0xB6-0x43,0x91-0x2A,0x41+0x32,0x7A-0x19,0xC6-0x5B]
        return String(data: Data(OBF), encoding: .utf8)
    }
    
    var validator: JWT<AppPayload> {
        JWT(
            pemURL: Bundle.main.url(forResource: "meeplemeet_ecdsa-public", withExtension: "pem"),
            payloadType: AppPayload.self
        )
    }

    mutating func login(email: String, password: String) async throws -> LoginResponse {
        let credentials = Data("\(email):\(password)".utf8).base64EncodedString()
        let response = try await getJSON(
            .request(.post, url: .login, token: credentials, authentication: .basic),
            type: LoginResponse.self
        )
        authToken = Data(response.token.utf8)
        return response
    }

    func register(name: String, email: String, password: String) async throws {
        let request = RegisterRequest(name: name, email: email, password: password)
        try await getStatus(.request(.post, url: .register, body: request, token: key, authentication: .xAPIKey), status: 201)
    }

    mutating func validateJWT(jwt: String) async throws {
        do {
            let payload = try await validator.validateJWT(jwt: jwt)
            guard payload.expiration > Date() else {
                throw JWTError.tokenExpired
            }
            guard payload.issuer == "MeepleMeetAPI" else {
                throw JWTError.invalidSignature
            }
        } catch JWTError.tokenExpired {
            try await logout()
            throw JWTError.tokenExpired
        }
    }

    func getUser(jwt: String) async throws -> AuthenticatedUser {
        try await getJSON(
            .request(url: .getUser, token: jwt),
            type: AuthenticatedUser.self
        )
    }

    mutating func logout() async throws {
        guard let authToken,
              let jwt = String(data: authToken, encoding: .utf8) else { return }
        try await getStatus(.request(url: .logout, token: jwt), status: 202)
        self.authToken = nil
    }
}
