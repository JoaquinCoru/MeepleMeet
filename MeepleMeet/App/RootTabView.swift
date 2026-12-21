//
//  RootTabView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 31/10/2026.
//

import SwiftUI

struct RootTabView: View {
    @Environment(GamesVM.self) private var gamesViewModel
    @Environment(LibraryVM.self) private var libraryViewModel
    @Environment(\.libraryActor) private var libraryActor
    @Environment(MeetupsVM.self) private var meetupsViewModel
    @Environment(AuthVM.self) private var authViewModel
    @State private var selectedTab: AppTab = .inicio
    @State private var meetupPath: [UUID] = []

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                switch authViewModel.state {
                case .authenticated:
                    AuthenticatedHomeView(
                        nextMeetup: meetupsViewModel.nextMeetup,
                        onOpenGames: { selectedTab = .juegos },
                        onOpenMeetups: {
                            selectedTab = .quedadas
                            meetupPath = []
                        },
                        onOpenMeetup: { meetupID in
                            meetupPath = [meetupID]
                            selectedTab = .quedadas
                        },
                        onOpenLibrary: { selectedTab = .ludoteca },
                        onRequestLogin: { selectedTab = .perfil }
                    )
                case .notAuthenticated:
                    GuestHomeView(
                        onOpenGames: { selectedTab = .juegos },
                        onOpenMeetups: {
                            meetupPath = []
                            selectedTab = .quedadas
                        },
                        onRequestLogin: { selectedTab = .perfil }
                    )
                case .notChecked, .checkingSession:
                    SessionRestoreView()
                case .restoreError(let errorMessage):
                    SessionRestoreView(errorMessage: errorMessage) {
                        Task { await authViewModel.restoreSession() }
                    }
                }
            }
            .task(id: authenticatedUserID) {
                await meetupsViewModel.loadLatestJoinedMeetup(for: authenticatedUserID)
            }
            .tabItem { Label(AppTab.inicio.title, systemImage: AppTab.inicio.symbol) }
            .tag(AppTab.inicio)

            GamesView(onSearchMeetups: {
                selectedTab = .quedadas
                meetupPath = []
            }, onRequestLogin: {
                selectedTab = .perfil
            })
            .environment(gamesViewModel)
            .tabItem { Label(AppTab.juegos.title, systemImage: AppTab.juegos.symbol) }
            .tag(AppTab.juegos)

            NavigationStack(path: $meetupPath) {
                MeetupsView(onSearchMeetups: {
                    selectedTab = .quedadas
                    meetupPath = []
                }, onRequestLogin: {
                    selectedTab = .perfil
                })
            }
            .tabItem { Label(AppTab.quedadas.title, systemImage: AppTab.quedadas.symbol) }
            .tag(AppTab.quedadas)

            NavigationStack {
                GameLibraryView {
                    selectedTab = .juegos
                } onSearchMeetups: {
                    selectedTab = .quedadas
                    meetupPath = []
                } onRequestLogin: {
                    selectedTab = .perfil
                }
                .environment(libraryViewModel)
            }
            .tabItem { Label(AppTab.ludoteca.title, systemImage: AppTab.ludoteca.symbol) }
            .tag(AppTab.ludoteca)

            NavigationStack {
                ProfileView(onOpenLibrary: {
                    selectedTab = .ludoteca
                }, onExploreGames: {
                    selectedTab = .juegos
                }, onOpenMeetups: {
                    selectedTab = .quedadas
                })
            }
            .tabItem { Label(AppTab.perfil.title, systemImage: AppTab.perfil.symbol) }
            .tag(AppTab.perfil)
        }
        .task {
            await authViewModel.restoreSession()
        }
        .task(id: authenticatedUserID) {
            guard let libraryActor else { return }
            let userID = authenticatedUserID
            libraryViewModel.reset()
            if let userID {
                await libraryViewModel.loadLibraryGames {
                    try Task.checkCancellation()
                    try await libraryActor.setSession(userID: userID)
                    try Task.checkCancellation()
                    try await libraryActor.loadLibraryGames(for: userID)
                }
                guard !Task.isCancelled else { return }
                await libraryViewModel.loadLatestGame {
                    try await libraryActor.getLatestGame()
                }
            } else {
                do {
                    try await libraryActor.setSession(userID: nil)
                } catch {
                    libraryViewModel.showLoadError(error)
                }
            }
        }
        .onChange(of: selectedTab) { _, tab in
            guard tab == .inicio, let userID = authenticatedUserID else { return }
            Task {
                await meetupsViewModel.refreshNextMeetup(for: userID)
            }
        }
    }

    private var authenticatedUserID: UUID? {
        guard case .authenticated(let user) = authViewModel.state else { return nil }
        return user.id
    }
}

#Preview(traits: .gamesSampleData) {
    RootTabView()
        .environment(MeetupsVM(meetups: MeetupSampleData.meetups))
}
