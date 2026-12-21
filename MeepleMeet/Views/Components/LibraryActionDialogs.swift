//
//  LibraryActionDialogs.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 28/11/2026.
//

import SwiftUI

struct LibraryActionDialogs: ViewModifier {
    var onRemovalCompleted: (UUID) -> Void = { _ in }

    @Environment(AuthVM.self) private var authViewModel
    @Environment(LibraryVM.self) private var libraryViewModel
    @Environment(\.libraryActor) private var libraryActor

    func body(content: Content) -> some View {
        @Bindable var bindableLibraryViewModel = libraryViewModel

        content
            .alert(libraryViewModel.actionAlertTitle, isPresented: $bindableLibraryViewModel.isShowingActionAlert) {
                switch libraryViewModel.actionState {
                case .confirmingRemoval:
                    Button("Cancelar", role: .cancel) {
                        libraryViewModel.cancelRemovalConfirmation()
                    }
                    Button("Quitar", role: .destructive) {
                        guard case .authenticated(let user) = authViewModel.state,
                              let libraryActor, let game = libraryViewModel.beginRemoval() else { return }
                        Task {
                            let result = await libraryViewModel.confirmRemoval(game) {
                                try await libraryActor.removeGame(id: game.id, for: user.id)
                            }
                            if result == .succeeded {
                                onRemovalCompleted(game.id)
                                await libraryViewModel.loadLatestGame {
                                    try await libraryActor.getLatestGame()
                                }
                            } else if result == .sessionExpired {
                                await authViewModel.invalidateSession()
                            }
                        }
                    }
                case .failed:
                    Button("Aceptar", role: .cancel) {}
                case .idle, .adding, .removing:
                    Button("Aceptar", role: .cancel) {}
                }
            } message: {
                if let game = libraryViewModel.pendingRemovalGame {
                    Text("¿Quieres quitar «\(game.title)» de tu ludoteca?")
                } else if let message = libraryViewModel.actionErrorMessage {
                    Text(message)
                }
            }
    }
}
