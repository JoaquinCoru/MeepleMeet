//
//  MeetupDetailView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 10/12/2026.
//

import SwiftUI

struct MeetupDetailView: View {
    let meetupID: UUID
    var onSearchMeetups: () -> Void
    var onRequestLogin: () -> Void

    @Environment(MeetupDetailVM.self) private var viewModel
    @Environment(AuthVM.self) private var authViewModel
    @State private var selectedGame: GameCatalogItem?
    @State private var isShowingGameAlert = false
    @State private var gameAlertTitle = ""
    @State private var gameAlertMessage = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                if viewModel.isLoading || (viewModel.meetup == nil && viewModel.errorMessage == nil) {
                    ProgressView("Cargando quedada…")
                        .frame(maxWidth: .infinity, minHeight: 320)
                } else if let meetup = viewModel.meetup {
                    meetupSummary(meetup)

                    VStack(alignment: .leading, spacing: 12) {
                        sectionTitle("¿Qué vamos a jugar?")
                        gameCard(meetup)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        sectionTitle("Participantes")
                        participantsCard(meetup)
                    }
                } else {
                    ContentUnavailableView {
                        Label("No se pudo cargar la quedada", systemImage: "wifi.exclamationmark")
                    } description: {
                        Text(viewModel.errorMessage ?? "Inténtalo de nuevo más tarde.")
                    } actions: {
                        Button("Reintentar") {
                            Task { await viewModel.loadMeetup(id: meetupID) }
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 320)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
        .background(Color.meetupCanvas.ignoresSafeArea())
        .navigationDestination(item: $selectedGame) { game in
            GameDetailView(
                game: game,
                onSearchMeetups: onSearchMeetups,
                onRequestLogin: onRequestLogin
            )
        }
        .task(id: meetupID) {
            await viewModel.loadMeetup(id: meetupID)
            if let meetup = viewModel.meetup {
                await viewModel.loadCatalogGame(named: meetup.game)
            }
        }
        .alert(gameAlertTitle, isPresented: $isShowingGameAlert) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text(gameAlertMessage)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let meetup = viewModel.meetup,
               case .authenticated(let user) = authViewModel.state {
                participationButton(for: action(for: user, in: meetup))
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 8)
                    .background(Color.meetupCanvas)
            }
        }
    }

    private func participationButton(for action: ParticipationAction) -> some View {
        Button {} label: {
            Label(action.title, systemImage: action.symbol)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .foregroundStyle(action.foregroundColor)
                .background(action.backgroundColor, in: Capsule())
                .overlay {
                    if case .leave = action {
                        Capsule()
                            .stroke(Color.trash, lineWidth: 1)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    private func action(for user: AuthenticatedUser, in meetup: Meetup) -> ParticipationAction {
        if user.id == meetup.host.id {
            return .delete
        }
        if meetup.participants.contains(where: { $0.id == user.id }) {
            return .leave
        }
        return .join
    }

    private enum ParticipationAction {
        case join
        case leave
        case delete

        var title: String {
            switch self {
            case .join: "Apuntarme a la partida"
            case .leave: "Desapuntarme de la partida"
            case .delete: "Eliminar partida"
            }
        }

        var symbol: String {
            switch self {
            case .join: "checkmark"
            case .leave: "xmark"
            case .delete: "trash"
            }
        }

        var foregroundColor: Color {
            switch self {
            case .join, .delete: .meetupDetailPrimary
            case .leave: .trash
            }
        }

        var backgroundColor: Color {
            switch self {
            case .join: .meetupActionGreen
            case .leave: .meetupPreview
            case .delete: .trash
            }
        }
    }

    private func meetupSummary(_ meetup: Meetup) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(availabilityLabel(for: meetup))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.meetupAvailabilityText)
                .padding(.horizontal, 11)
                .padding(.vertical, 5)
                .background(Color.meetupAvailabilityBackground, in: Capsule())

            Text(meetup.title)
                .font(.title.weight(.bold))
                .foregroundStyle(Color.meetupDetailPrimary)
                .fixedSize(horizontal: false, vertical: true)

            Text("Partida organizada por \(meetup.host.name)")
                .font(.body)
                .foregroundStyle(Color.meetupDetailSecondary)

            Rectangle()
                .fill(Color.meetupDetailDivider)
                .frame(height: 1)
                .padding(.vertical, 3)

            VStack(alignment: .leading, spacing: 18) {
                detailRow(
                    symbol: "calendar",
                    title: dateLabel(for: meetup),
                    subtitle: "Fecha y hora de la partida"
                )
                detailRow(
                    symbol: "mappin.circle",
                    title: meetup.location,
                    subtitle: "Lugar indicado por el organizador"
                )
                detailRow(
                    symbol: "person.2",
                    title: "\(meetup.participants.count) de \(meetup.capacity) plazas ocupadas",
                    subtitle: "Plazas disponibles: \(meetup.availablePlaces)"
                )
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.meetupDetailCard, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func gameCard(_ meetup: Meetup) -> some View {
        Button {
            openGameDetails(for: meetup.game)
        } label: {
            HStack(spacing: 14) {
                gameImage

                VStack(alignment: .leading, spacing: 5) {
                    Text(meetup.game)
                        .font(.headline)
                        .foregroundStyle(Color.meetupInk)
                    Text(viewModel.isSearchingGame ? "Buscando en el catálogo…" : "Ver detalles del juego")
                        .font(.subheadline)
                        .foregroundStyle(Color.meetupUnselected)
                }

                Spacer(minLength: 4)

                if viewModel.isSearchingGame {
                    ProgressView()
                } else {
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Color.meetupUnselected)
                        .accessibilityHidden(true)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.meetupPreview, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(viewModel.isSearchingGame)
    }

    @ViewBuilder
    private var gameImage: some View {
        if let imageURL = viewModel.catalogGame?.imageURL {
            AsyncImage(url: imageURL) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                } else if phase.error != nil {
                    defaultGameImage
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.sand)
                }
            }
            .frame(width: 76, height: 76)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        } else {
            defaultGameImage
        }
    }

    private var defaultGameImage: some View {
        Image(systemName: "die.face.5")
            .font(.title2)
            .foregroundStyle(Color.meetupInk)
            .frame(width: 76, height: 76)
            .background(Color.sand, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func openGameDetails(for name: String) {
        if let game = viewModel.catalogGame {
            selectedGame = game
        } else if let error = viewModel.gameSearchError {
            gameAlertTitle = "No se pudo buscar el juego"
            gameAlertMessage = "\(error) Inténtalo de nuevo más tarde."
            isShowingGameAlert = true
        } else {
            gameAlertTitle = "Juego no disponible"
            gameAlertMessage = "No encontramos información de \(name) en el catálogo. Puedes pedir a un administrador que lo añada."
            isShowingGameAlert = true
        }
    }

    private func participantsCard(_ meetup: Meetup) -> some View {
        let participants = orderedParticipants(for: meetup)

        return VStack(spacing: 14) {
            ForEach(participants) { participant in
                HStack(spacing: 12) {
                    Image(systemName: "person")
                        .font(.body.weight(.medium))
                        .foregroundStyle(Color.meetupParticipantIcon)
                        .frame(width: 48, height: 48)
                        .background(Color.meetupParticipantAvatar, in: Circle())

                    Text(participant.name)
                        .font(.body)
                        .foregroundStyle(Color.meetupInk)

                    Spacer()

                    if participant.id == meetup.host.id {
                        Text("Organiza")
                            .font(.subheadline)
                            .foregroundStyle(Color.meetupInk)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 5)
                            .background(Color.meetupDetailOrganizerBadge, in: Capsule())
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.meetupPreview, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func orderedParticipants(for meetup: Meetup) -> [MeetupUser] {
        guard let host = meetup.participants.first(where: { $0.id == meetup.host.id }) else {
            return meetup.participants
        }

        return [host] + meetup.participants.filter { $0.id != host.id }
    }

    private func availabilityLabel(for meetup: Meetup) -> String {
        let places = meetup.availablePlaces
        return places == 0 ? "Completa" : "\(places) \(places == 1 ? "plaza libre" : "plazas libres")"
    }

    private func dateLabel(for meetup: Meetup) -> String {
        let spanish = Locale(identifier: "es_ES")
        let date = meetup.startsAt.formatted(.dateTime.day().month(.abbreviated).locale(spanish))
        let time = meetup.startsAt.formatted(.dateTime.hour().minute().locale(spanish))
        return "\(date) · \(time)"
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.title2.weight(.bold))
            .foregroundStyle(Color.meetupInk)
    }

    private func detailRow(symbol: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.title3.weight(.medium))
                .foregroundStyle(Color.meetupDetailPrimary)
                .frame(width: 28, alignment: .leading)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline.weight(.medium))
                    .foregroundStyle(Color.meetupDetailPrimary)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Color.meetupDetailSecondary)
            }
        }
    }
}

#Preview("Detalle de quedada", traits: .meetupSampleData) {
    NavigationStack {
        MeetupDetailView(
            meetupID: MeetupSampleData.meetups[0].id,
            onSearchMeetups: {},
            onRequestLogin: {}
        )
            .environment(MeetupDetailVM(meetup: MeetupSampleData.meetups[0]))
    }
}
