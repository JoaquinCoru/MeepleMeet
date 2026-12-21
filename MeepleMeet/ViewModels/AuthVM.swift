//
//  AuthVM.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 19/11/2026.
//

import Foundation
import Mastery26
import Observation

enum AuthState {
    case notChecked
    case checkingSession
    case restoreError(String)
    case authenticated(AuthenticatedUser)
    case notAuthenticated
}

enum LoginFormAlert {
    case passwordRecovery
    case registrationSucceeded
    case registrationFailed

    var title: String {
        switch self {
        case .passwordRecovery: "Muy pronto"
        case .registrationSucceeded: "Cuenta creada"
        case .registrationFailed: "No se pudo crear la cuenta"
        }
    }

    var message: String {
        switch self {
        case .passwordRecovery: "La recuperación de contraseña estará disponible próximamente."
        case .registrationSucceeded: "Tu cuenta se ha creado correctamente. Ya puedes iniciar sesión."
        case .registrationFailed: "Comprueba los datos. Es posible que el correo ya esté registrado o que la contraseña tenga menos de 8 caracteres."
        }
    }
}

@Observable @MainActor
final class AuthVM {
    private let installationMarkerKey = "hasCompletedInitialInstallation"

    private(set) var state: AuthState
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var isCreatingAccount = false
    private(set) var isPasswordVisible = false
    private(set) var formAlert: LoginFormAlert?
    var displayName = ""
    var email = ""
    var password = ""

    var canSubmitForm: Bool {
        guard !isLoading, !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !password.isEmpty else { return false }
        return !isCreatingAccount || !displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var isShowingFormAlert: Bool {
        get { formAlert != nil }
        set {
            if !newValue { formAlert = nil }
        }
    }

    init(state: AuthState = .notChecked) {
        self.state = state
    }

    func toggleFormMode() {
        guard !isLoading else { return }
        isCreatingAccount.toggle()
        password = ""
        isPasswordVisible = false
        clearError()
    }

    func togglePasswordVisibility() {
        isPasswordVisible.toggle()
    }

    func showPasswordRecoveryNotice() {
        formAlert = .passwordRecovery
    }

    func submitForm() async {
        guard canSubmitForm else { return }
        clearError()
        if isCreatingAccount {
            let succeeded = await register(name: displayName, email: email, password: password)
            formAlert = succeeded ? .registrationSucceeded : .registrationFailed
            if succeeded {
                password = ""
                isPasswordVisible = false
            }
        } else {
            await login(email: email, password: password)
            if case .authenticated = state {
                password = ""
                isPasswordVisible = false
            }
        }
    }

    func restoreSession() async {
        switch state {
        case .notChecked, .restoreError(_):
            state = .checkingSession
        case .checkingSession, .authenticated, .notAuthenticated:
            return
        }

        // Keychain items may survive an app uninstall. UserDefaults is removed
        // with the app, so a missing marker identifies a fresh installation.
        let defaults = UserDefaults.standard
        if !defaults.bool(forKey: installationMarkerKey) {
            _ = await logout()
            defaults.set(true, forKey: installationMarkerKey)
        }

        let repository = Repository()
        guard let jwt = await repository.jwt else {
            state = .notAuthenticated
            return
        }

        do {
            let security = Security()
            let user = try await security.getUser(jwt: jwt)
            state = .authenticated(user)
        } catch NetworkError.status(401) {
            _ = await logout()
            state = .notAuthenticated
        } catch {
            state = .restoreError("No se ha podido comprobar tu sesión. Comprueba tu conexión e inténtalo de nuevo.")
        }
    }

    func invalidateSession() async {
        _ = await logout()
        state = .notAuthenticated
    }

    func login(email: String, password: String) async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        var security = Security()
        do {
            let response = try await security.login(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                password: password
            )
            state = .authenticated(response.user)
        } catch {
            errorMessage = "No se pudo iniciar sesión. Comprueba tus datos e inténtalo de nuevo."
        }
    }

    func register(name: String, email: String, password: String) async -> Bool {
        guard !isLoading else { return false }
        isLoading = true
        defer { isLoading = false }

        do {
            try await Security().register(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                email: email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                password: password
            )
            return true
        } catch {
            return false
        }
    }

    func clearError() {
        errorMessage = nil
    }
    
    func logout() async -> Bool {
        var security = Security()
        do {
            try await security.logout()
            return true
        } catch {
            print("Error: \(error)")
            return false
        }
    }
}
