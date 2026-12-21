//
//  MeepleMeet.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 31/10/2026.
//

import SwiftData
import SwiftUI

@main
struct MeepleMeet: App {
    @State private var gamesViewModel = GamesVM()
    @State private var meetupsViewModel = MeetupsVM()
    @State private var libraryViewModel = LibraryVM()
    @State private var authViewModel = AuthVM()
    
    private let modelContainer: ModelContainer
    private let libraryActor: LibraryActor
    
    init() {
        do {
            let container = try ModelContainer(for: LibraryGame.self)
            modelContainer = container
            libraryActor = LibraryActor(modelContainer: container)
        } catch {
            fatalError("Error al crear SwiftData: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(\.libraryActor, libraryActor)
                .environment(gamesViewModel)
                .environment(meetupsViewModel)
                .environment(libraryViewModel)
                .environment(authViewModel)
        }
        .modelContainer(modelContainer)
    }
}

private struct LibraryActorKey: EnvironmentKey {
    static let defaultValue: LibraryActor? = nil
}

extension EnvironmentValues {
    var libraryActor: LibraryActor? {
        get { self[LibraryActorKey.self] }
        set { self[LibraryActorKey.self] = newValue }
    }
}
