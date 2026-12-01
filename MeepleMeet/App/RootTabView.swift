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
    @Environment(AuthVM.self) private var authViewModel
    @State private var selectedTab: AppTab = .inicio

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tabItem { Label(AppTab.inicio.title, systemImage: AppTab.inicio.symbol) }
            .tag(AppTab.inicio)

            GamesView(onSearchMeetups: {
                selectedTab = .quedadas
            }, onRequestLogin: {
                selectedTab = .perfil
            })
            .environment(gamesViewModel)
            .tabItem { Label(AppTab.juegos.title, systemImage: AppTab.juegos.symbol) }
            .tag(AppTab.juegos)

            NavigationStack {
                MeetupsView()
            }
            .tabItem { Label(AppTab.quedadas.title, systemImage: AppTab.quedadas.symbol) }
            .tag(AppTab.quedadas)

            NavigationStack {
                GameLibraryView {
                    selectedTab = .juegos
                } onSearchMeetups: {
                    selectedTab = .quedadas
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
    }
}

#Preview(traits: .gamesSampleData) {
    RootTabView()
}
