//
//  MeetupDetailView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 10/12/2026.
//

import SwiftUI

struct MeetupDetailView: View {
    let meetupID: UUID

    @Environment(MeetupDetailVM.self) private var viewModel
    @Environment(AuthVM.self) private var authViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Button {
                    dismiss()
                } label: {
                    Label("Volver a quedadas", systemImage: "arrow.left")
                        .font(.body.weight(.medium))
                        .foregroundStyle(Color.meetupActionGreen)
                }
                .buttonStyle(.plain)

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
        .task(id: meetupID) {
            await viewModel.loadMeetup(id: meetupID)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if viewModel.meetup != nil, case .authenticated = authViewModel.state {
                Button {} label: {
                    Label("Apuntarme a la partida", systemImage: "checkmark")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .foregroundStyle(Color.meetupDetailPrimary)
                        .background(Color.meetupActionGreen, in: Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 8)
                .background(Color.meetupCanvas)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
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
        HStack(spacing: 14) {
            Image(systemName: "die.face.5")
                .font(.title2)
                .foregroundStyle(Color.meetupInk)
                .frame(width: 76, height: 76)
                .background(Color.sand, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            VStack(alignment: .leading, spacing: 5) {
                Text(meetup.game)
                    .font(.headline)
                    .foregroundStyle(Color.meetupInk)
                Text("Ver detalles del juego")
                    .font(.subheadline)
                    .foregroundStyle(Color.meetupUnselected)
            }

            Spacer(minLength: 4)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.medium))
                .foregroundStyle(Color.meetupUnselected)
                .accessibilityHidden(true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.meetupPreview, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func participantsCard(_ meetup: Meetup) -> some View {
        VStack(spacing: 14) {
            ForEach(meetup.participants) { participant in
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
        MeetupDetailView(meetupID: MeetupSampleData.meetups[0].id)
            .environment(MeetupDetailVM(meetup: MeetupSampleData.meetups[0]))
    }
}
