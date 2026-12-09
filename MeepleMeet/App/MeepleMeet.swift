//
//  MeepleMeet.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 31/10/2026.
//

import SwiftUI

@main
struct MeepleMeet: App {
    @State private var gamesViewModel = GamesVM()
    @State private var meetupsViewModel = MeetupsVM()
    @State private var libraryViewModel = LibraryVM()
    @State private var authViewModel = AuthVM()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(gamesViewModel)
                .environment(meetupsViewModel)
                .environment(libraryViewModel)
                .environment(authViewModel)
        }
    }
}
