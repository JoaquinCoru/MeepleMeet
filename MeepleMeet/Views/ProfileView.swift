//
//  ProfileView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 31/10/2026.
//

import SwiftData
import SwiftUI

struct ProfileView: View {
    var onOpenLibrary: () -> Void = {}
    var onExploreGames: () -> Void = {}
    var onOpenMeetups: () -> Void = {}

    @Environment(AuthVM.self) private var authViewModel
    @Environment(LibraryVM.self) private var libraryViewModel
    @Environment(GamesVM.self) private var gamesViewModel
    @Query private var cachedGames: [LibraryGame]
    @State private var isShowingLogoutConfirmation = false

    var body: some View {
        Group {
            switch authViewModel.state {
            case .notChecked, .checkingSession:
                SessionRestoreView()
            case .restoreError(let errorMessage):
                SessionRestoreView(errorMessage: errorMessage) {
                    Task { await authViewModel.restoreSession() }
                }
            case .authenticated(let user):
                loggedInProfile(user: user)
            case .notAuthenticated:
                LoginView()
            }
        }
        .navigationTitle("Perfil")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if case .authenticated = authViewModel.state {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingLogoutConfirmation = true
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundStyle(.red)
                    }
                    .accessibilityLabel("Cerrar sesión")
                }
            }
        }
        .alert("¿Cerrar sesión?", isPresented: $isShowingLogoutConfirmation) {
            Button("Cancelar", role: .cancel) {}
            Button("Cerrar sesión", role: .destructive) {
                Task { await authViewModel.invalidateSession() }
            }
        } message: {
            Text("Tendrás que iniciar sesión de nuevo para acceder a tu perfil y ludoteca.")
        }
    }

    private func loggedInProfile(user: AuthenticatedUser) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                PlayerProfileCard(user: user)

                VStack(alignment: .leading, spacing: 14) {
                    ProfileSectionHeading(title: "Tu mundo de juegos", subtitle: "Todo lo que tienes en marcha")
                    HStack(spacing: 12) {
                        ProfileStatCard(
                            title: "En tu ludoteca",
                            value: libraryGameCount.map(String.init),
                            symbol: "books.vertical.fill",
                            tint: .profileForest
                        ) {
                            onOpenLibrary()
                        }
                        ProfileStatCard(
                            title: "Por descubrir",
                            value: undiscoveredGameCount.map(String.init),
                            symbol: "sparkles",
                            tint: .profileAmber
                        ) {
                            onExploreGames()
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 14) {
                    ProfileSectionHeading(title: "Accesos rápidos")
                    VStack(spacing: 10) {
                        ProfileQuickAccessRow(
                            title: "Mi ludoteca",
                            subtitle: "Consulta y organiza tus juegos",
                            symbol: "books.vertical.fill",
                            tint: .profileForest,
                            action: onOpenLibrary
                        )
                        ProfileQuickAccessRow(
                            title: "Explorar juegos",
                            subtitle: "Encuentra tu próxima partida",
                            symbol: "die.face.5.fill",
                            tint: .profileAmber,
                            action: onExploreGames
                        )
                        ProfileQuickAccessRow(
                            title: "Buscar quedadas",
                            subtitle: "Encuentra gente con quien jugar",
                            symbol: "person.3.fill",
                            tint: .profileIndigo,
                            action: onOpenMeetups
                        )
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .task {
            await gamesViewModel.loadGames()
        }
    }

    private var libraryGames: [LibraryGame] {
        guard case .authenticated(let user) = authViewModel.state else { return [] }
        return cachedGames.filter { $0.userID == user.id }
    }

    private var libraryGameCount: Int? {
        if libraryGames.isEmpty, case .idle = libraryViewModel.state { return nil }
        if libraryGames.isEmpty, case .loading = libraryViewModel.state { return nil }
        if libraryGames.isEmpty, case .failed = libraryViewModel.state { return nil }
        return libraryGames.count
    }

    private var undiscoveredGameCount: Int? {
        guard libraryGameCount != nil,
              case .loaded(let catalogGames) = gamesViewModel.state else { return nil }
        let ownedIDs = Set(libraryGames.map(\.id))
        return catalogGames.filter { !ownedIDs.contains($0.id) }.count
    }
}

#Preview("Perfil", traits: .gamesSampleData) {
    NavigationStack {
        ProfileView()
    }
}
