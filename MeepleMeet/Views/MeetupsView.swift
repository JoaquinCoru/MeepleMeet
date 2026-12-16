//
//  MeetupsView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 31/10/2026.
//

import SwiftUI

struct MeetupsView: View {
    var onSearchMeetups: () -> Void = {}
    var onRequestLogin: () -> Void = {}
    @Environment(AuthVM.self) private var authViewModel
    @Environment(MeetupsVM.self) private var viewModel
    @State private var isShowingCreateMeetup = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Quedadas")
                            .font(.largeTitle.bold())
                            .foregroundStyle(Color.meetupInk)
                        Text("Mesas abiertas para nuevos jugadores.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 12)

                    meetupContent
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
        }
        .background(Color.meetupCanvas.ignoresSafeArea())
        .task {
            await viewModel.loadMeetups()
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if case .authenticated = authViewModel.state {
                Button {
                    isShowingCreateMeetup = true
                } label: {
                    Label("Crear una quedada", systemImage: "plus")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .foregroundStyle(.white)
                        .background(Color.meetupActionGreen, in: Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 8)
                .background(Color.meetupCanvas)
            }
        }
        .sheet(isPresented: $isShowingCreateMeetup) {
            CreateMeetupView {
                Task { await viewModel.refreshMeetups() }
            }
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .navigationDestination(for: UUID.self) { meetupID in
            MeetupDetailView(
                meetupID: meetupID,
                onSearchMeetups: onSearchMeetups,
                onRequestLogin: onRequestLogin
            )
                .environment(MeetupDetailVM())
        }
        .navigationTitle("Quedadas")
        .navigationBarTitleDisplayMode(.inline)
        .task {
           await viewModel.refreshMeetups()
        }
    }

    @ViewBuilder
    private var meetupContent: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Cargando quedadas…")
                .frame(maxWidth: .infinity, minHeight: 220)
        case .failed(_):
            ContentUnavailableView {
                Label("No se pudieron cargar las quedadas", systemImage: "wifi.exclamationmark")
            } description: {
                Text("Inicia sesión o inténtalo más tarde")
            } actions: {
                Button("Reintentar") {
                    Task { await viewModel.loadMeetups() }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 220)
        case .loaded(let meetups) where meetups.isEmpty:
            ContentUnavailableView {
                Label("Aún no hay quedadas", systemImage: "person.3")
            } description: {
                Text("Cuando haya partidas abiertas cerca de ti, aparecerán aquí.")
            }
            .frame(maxWidth: .infinity, minHeight: 220)
        case .loaded(let meetups):
            LazyVStack(spacing: 12) {
                ForEach(meetups) { meetup in
                    MeetupListItemView(meetup: meetup)
                }
            }
        }
    }
}

#Preview(traits: .meetupSampleData) {
    NavigationStack {
        MeetupsView()
    }
}
