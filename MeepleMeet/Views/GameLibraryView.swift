//
//  GameLibraryView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 31/10/2026.
//

import SwiftData
import SwiftUI

struct GameLibraryView: View {
    var onExploreGames: () -> Void = {}
    var onSearchMeetups: () -> Void = {}
    var onRequestLogin: () -> Void = {}
    @Environment(AuthVM.self) private var authViewModel
    @Environment(LibraryVM.self) private var viewModel
    @Environment(\.libraryActor) private var libraryActor
    @Query(sort: \LibraryGame.title) private var cachedGames: [LibraryGame]
    @State private var path: [GameCatalogItem] = []

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                switch authViewModel.state {
                case .notChecked, .checkingSession:
                    SessionRestoreView()
                case .restoreError(let errorMessage):
                    SessionRestoreView(errorMessage: errorMessage) {
                        Task { await authViewModel.restoreSession() }
                    }
                case .authenticated(_):
                    libraryList
                case .notAuthenticated:
                    LibraryNoSessionView(onRequestLogin: onRequestLogin)
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationBarHidden(true)
            .modifier(LibraryActionDialogs())
            .navigationDestination(for: GameCatalogItem.self) { game in
                GameDetailView(
                    game: game,
                    onSearchMeetups: onSearchMeetups,
                    onRequestLogin: onRequestLogin
                )
            }
        }
    }

    private var libraryList: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Mi ludoteca")
                            .font(.largeTitle.bold())
                            .foregroundStyle(.libraryAccent)
                        Text("Los juegos que puedes llevar a la mesa.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 2)

                    summaryCard
                }
                .padding(.vertical, 4)
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .listRowBackground(Color.clear)
            }

            Section {
                if case .failed(let errorMessage) = viewModel.state {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Button("Reintentar") {
                            guard case .authenticated(let user) = authViewModel.state,
                                  let libraryActor else { return }
                            Task {
                                await viewModel.loadLibraryGames {
                                    try await libraryActor.setSession(userID: user.id)
                                    try await libraryActor.loadLibraryGames(for: user.id)
                                }
                            }
                        }
                    }
                }
                if libraryGames.isEmpty {
                    switch viewModel.state {
                    case .idle, .loading:
                        ProgressView("Cargando tu ludoteca…")
                            .frame(maxWidth: .infinity)
                            .listRowBackground(Color.clear)
                    case .failed:
                        EmptyView()
                    case .loaded:
                        ContentUnavailableView {
                            Label("Tu ludoteca está vacía", systemImage: "books.vertical")
                        } description: {
                            Text("Añade juegos desde el catálogo para compartir qué puedes llevar a la mesa.")
                        }
                        .padding(.vertical, 8)
                    }
                } else {
                    ForEach(libraryGames) { storedGame in
                        let game = storedGame.toCatalogItem()
                        GameListItemView(
                            game: game,
                            trailingSymbol: nil,
                            onSelect: { path.append(game) },
                            onDelete: {
                                viewModel.requestRemovalConfirmation(for: game)
                            }
                        )
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .listRowBackground(Color.clear)
                    }
                }
            }

            Section {
                Button(action: onExploreGames) {
                    Label("Añadir juegos", systemImage: "plus")
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.green)
                .overlay(Capsule().stroke(Color.green, lineWidth: 1))
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .listRowBackground(Color.clear)

                ownersPrompt
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .listRowSeparator(.hidden)
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "books.vertical")
                .font(.title3.weight(.medium))
            Text("\(libraryGameCount) \(libraryGameCount == 1 ? "juego" : "juegos")")
                .font(.title3.bold())
            Text("Tu colección personal")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.82))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.libraryAccent, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var libraryGames: [LibraryGame] {
        guard case .authenticated(let user) = authViewModel.state else { return [] }
        return cachedGames.filter { $0.userID == user.id }
    }

    private var libraryGameCount: Int {
        libraryGames.count
    }

    private var ownersPrompt: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("¿Buscas un juego de alguien?")
                .font(.headline)
                .foregroundStyle(.libraryAccent)
            Text("Abre el catálogo y consulta qué usuarios tienen cada título para encontrar posibilidades de partida.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onExploreGames) {
                Text("Buscar propietarios")
                    .font(.subheadline.weight(.medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(Color(uiColor: .tertiarySystemGroupedBackground), in: Capsule())
            }
            .buttonStyle(.plain)
            .foregroundStyle(.primary.opacity(0.75))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

#Preview("Mi ludoteca", traits: .gamesSampleData) {
    GameLibraryView()
}

#Preview("Ludoteca sin sesión") {
    GameLibraryView()
        .environment(LibraryVM())
        .environment(AuthVM(state: .notAuthenticated))
        .modelContainer(for: LibraryGame.self, inMemory: true)
}
