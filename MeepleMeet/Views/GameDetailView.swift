//
//  GameDetailView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 31/10/2026.
//

import SwiftUI

struct GameDetailView: View {
    let game: GameCatalogItem
    var onSearchMeetups: () -> Void
    var onRequestLogin: () -> Void

    @Environment(AuthVM.self) private var authViewModel
    @Environment(LibraryVM.self) private var libraryViewModel
    @Environment(\.libraryActor) private var libraryActor
    @State private var viewModel = GameDetailVM()

    private struct MembershipTaskID: Equatable {
        let gameID: UUID
        let userID: UUID
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                gameHeader

                VStack(alignment: .leading, spacing: 7) {
                    Text("Sobre el juego")
                        .font(.headline)
                        .foregroundStyle(Color.primary)

                    Text(game.description ?? "Descubre \(game.title) y disfruta de una nueva partida con tus amigos.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                gameFacts

                libraryButton

                ownersCard

                Button(action: onSearchMeetups) {
                    Label("Buscar quedadas de \(game.title)", systemImage: "calendar")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.accent)
                .background(.accent.opacity(0.07), in: Capsule())
                .overlay(Capsule().stroke(.accent.opacity(0.7), lineWidth: 1))

                if let rulesURL = game.rulesURL {
                    Link(destination: rulesURL) {
                        HStack(spacing: 8) {
                            Label("Consultar reglas oficiales", systemImage: "book")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .font(.footnote)
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.accent)
                        .padding(.horizontal, 2)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(game.title)
        .navigationBarTitleDisplayMode(.inline)
        .modifier(LibraryActionDialogs { gameID in
            if gameID == game.id {
                viewModel.updateMembership(false)
            }
        })
        .task(id: membershipTaskID) {
            if let membershipTaskID {
                await viewModel.checkMembership(for: membershipTaskID.gameID)
            }
        }
    }

    private var gameHeader: some View {
        HStack(spacing: 16) {
            gameImage
                .frame(width: 104, height: 126)

            VStack(alignment: .leading, spacing: 8) {
                Text(game.title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.primary)
                    .fixedSize(horizontal: false, vertical: true)

                if let category = game.category {
                    Text(category)
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.sand.opacity(0.65), in: Capsule())
                }

                if let playersLabel = game.playersLabel {
                    Label(playersLabel, systemImage: "person.2")
                }
                if let durationLabel = game.durationLabel {
                    Label(durationLabel, systemImage: "clock")
                }
            }
            .font(.caption)
            .foregroundStyle(Color.primary.opacity(0.76))

            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 158, alignment: .leading)
        .background(Color.sand, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    @ViewBuilder
    private var gameImage: some View {
        if let imageURL = game.imageURL {
            AsyncImage(url: imageURL) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFit()
                        .padding(5)
                } else if phase.error != nil {
                    imagePlaceholder
                } else {
                    ProgressView()
                        .tint(.accent)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.white.opacity(0.55), in: RoundedRectangle(cornerRadius: 15))
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .accessibilityLabel("Imagen de \(game.title)")
        } else {
            imagePlaceholder
        }
    }

    private var imagePlaceholder: some View {
        RoundedRectangle(cornerRadius: 15, style: .continuous)
            .fill(Color.white.opacity(0.55))
            .overlay {
                Text(game.placeholderEmoji ?? "🎲")
                    .font(.largeTitle)
            }
    }

    private var gameFacts: some View {
        HStack(spacing: 12) {
            factCard(title: "Jugadores", value: game.playersLabel ?? "Por confirmar", symbol: "person.2")
            factCard(title: "Duración", value: game.durationLabel ?? "Por confirmar", symbol: "clock")
        }
    }

    private func factCard(title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Image(systemName: symbol)
                .font(.subheadline)
                .foregroundStyle(.accent)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity, minHeight: 82, alignment: .leading)
        .padding(12)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private var libraryButton: some View {
        if case .authenticated = authViewModel.state {
            if let isInLibrary = viewModel.isInLibrary {
                libraryActionButton(isInLibrary: isInLibrary)
            } else if let message = viewModel.membershipError {
                VStack(spacing: 8) {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Button("Reintentar") {
                        Task { await viewModel.checkMembership(for: game.id) }
                    }
                }
                .frame(maxWidth: .infinity)
            } else {
                ProgressView("Comprobando tu ludoteca…")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
        } else {
            libraryActionButton(isInLibrary: false)
        }
    }

    private var membershipTaskID: MembershipTaskID? {
        guard case .authenticated(let user) = authViewModel.state else { return nil }
        return MembershipTaskID(gameID: game.id, userID: user.id)
    }

    private func libraryActionButton(isInLibrary: Bool) -> some View {
        let buttonState = libraryViewModel.buttonState(for: game.id, isInLibrary: isInLibrary)

        return VStack(spacing: 8) {
            Button {
                guard case .authenticated(let user) = authViewModel.state else {
                    onRequestLogin()
                    return
                }
                guard let libraryActor else { return }
                Task {
                    let result = await libraryViewModel.performLibraryAction(for: game, isInLibrary: isInLibrary) {
                        try await libraryActor.addGame(game, for: user.id)
                    }
                    if result == .succeeded {
                        viewModel.updateMembership(true)
                    } else if result == .sessionExpired {
                        await authViewModel.invalidateSession()
                    }
                }
            } label: {
                Group {
                    if buttonState == .adding {
                        HStack(spacing: 9) {
                            ProgressView().tint(.white)
                            Text("Añadiendo…")
                        }
                    } else if buttonState == .removing {
                        HStack(spacing: 9) {
                            ProgressView().tint(.white)
                            Text("Quitando…")
                        }
                    } else if buttonState == .inLibrary {
                        Label("Quitar de mi ludoteca", systemImage: "minus")
                    } else if hasAuthenticatedSession {
                        Label("Añadir a mi ludoteca", systemImage: "plus")
                    } else {
                        Label("Inicia sesión para añadir", systemImage: "person.crop.circle")
                    }
                }
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundStyle(buttonState.isEmphasized ? .white : .accent)
                .background(buttonState.isEmphasized ? .accent : .accent.opacity(0.08), in: Capsule())
                .overlay(Capsule().stroke(.accent, lineWidth: buttonState.isEmphasized ? 0 : 1))
            }
            .buttonStyle(.plain)
            .disabled(!libraryViewModel.canStartAction)
            .accessibilityHint(buttonState == .inLibrary ? "Quita este juego de tu ludoteca" : "Añade el juego a tu ludoteca")
        }
    }

    private var hasAuthenticatedSession: Bool {
        if case .authenticated(_) = authViewModel.state { return true }
        return false
    }

    private var ownersCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Personas que lo tienen")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                if let ownerCount = game.ownerCount {
                    Text("\(ownerCount)")
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(uiColor: .tertiarySystemGroupedBackground), in: Capsule())
                }
            }

            Text("En la versión real aparecerán aquí los perfiles públicos y opciones para conectar con la comunidad.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }
}

#Preview("Detalle del juego", traits: .gamesSampleData) {
    NavigationStack {
        GameDetailView(
            game: GamesSampleData.games[0],
            onSearchMeetups: {},
            onRequestLogin: {}
        )
    }
}
