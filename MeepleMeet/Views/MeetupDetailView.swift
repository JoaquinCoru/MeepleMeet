//
//  MeetupDetailView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 10/12/2026.
//

import SwiftUI

struct MeetupDetailView: View {
    let meetup: Meetup

    @Environment(AuthVM.self) private var authViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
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

                    meetupSummary

                    VStack(alignment: .leading, spacing: 12) {
                        sectionTitle("¿Qué vamos a jugar?")
                        gameCard
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        sectionTitle("Participantes")
                        participantsCard
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
        }
        .background(Color.meetupCanvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if case .authenticated = authViewModel.state {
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

    private var meetupSummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(availabilityLabel)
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
                    title: dateLabel,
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

    private var gameCard: some View {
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

    private var participantsCard: some View {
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

    private var availabilityLabel: String {
        let places = meetup.availablePlaces
        return places == 0 ? "Completa" : "\(places) \(places == 1 ? "plaza libre" : "plazas libres")"
    }

    private var dateLabel: String {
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
        MeetupDetailView(meetup: MeetupSampleData.meetups[0])
    }
}
