//
//  GuestHomeView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 17/12/2026.
//

import SwiftUI

struct GuestHomeView: View {
    var onOpenGames: () -> Void = {}
    var onOpenMeetups: () -> Void = {}
    var onRequestLogin: () -> Void = {}

    @Environment(MeetupsVM.self) private var meetupsViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                introduction
                openTables
                exploreSection
                guestInfo
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .background(Color.meetupCanvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await meetupsViewModel.loadMeetups()
        }
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("MEEPLEMEET")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                Text("Tu próxima gran partida")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color.meetupInk)
                    .fixedSize(horizontal: false, vertical: true)
                Text("puede empezar aquí. 🎲")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }

            Text("Descubre juegos y encuentra gente\ncon quien compartir mesa.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 4)

            Button(action: onRequestLogin) {
                Text("Acceder a mi cuenta")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                    .background(Color.meetupActionGreen, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var openTables: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Mesas abiertas")
                    .font(.title3.bold())
                    .foregroundStyle(Color.meetupInk)
                Spacer()
                Button("Ver todas", action: onOpenMeetups)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.meetupActionGreen)
            }

            switch meetupsViewModel.state {
            case .idle, .loading:
                ProgressView("Cargando mesas…")
                    .frame(maxWidth: .infinity, minHeight: 120)
            case .failed(let message):
                VStack(alignment: .leading, spacing: 8) {
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Button("Reintentar") {
                        Task { await meetupsViewModel.loadMeetups() }
                    }
                    .foregroundStyle(Color.meetupActionGreen)
                }
                .padding(18)
            case .loaded(let meetups):
                if let meetup = meetups
                    .filter({ $0.availablePlaces > 0 && $0.startsAt >= .now })
                    .min(by: { $0.startsAt < $1.startsAt })
                {
                    openTableCard(meetup)
                } else {
                    Text("Aún no hay mesas abiertas. Vuelve pronto para descubrir nuevas quedadas.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(18)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white, in: .rect(cornerRadius: 24))
                }
            }
        }
    }

    private func openTableCard(_ meetup: Meetup) -> some View {
        Button(action: onRequestLogin) {
            VStack(alignment: .leading, spacing: 8) {
                Text("\(meetup.availablePlaces) \(meetup.availablePlaces == 1 ? "PLAZA" : "PLAZAS")")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.meetupActionGreen)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.meetupActionGreen.opacity(0.12), in: Capsule())

                Text(meetup.title)
                    .font(.title2.bold())
                    .foregroundStyle(Color.meetupInk)
                    .fixedSize(horizontal: false, vertical: true)

                Text("\(meetup.startsAt.formatted(.dateTime.weekday(.wide).hour().minute().locale(Locale(identifier: "es_ES")))) · \(meetup.location)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text("\(meetup.participants.count)/\(meetup.capacity) jugadores")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text("Inicia sesión para ver detalles y unirte")
                    .font(.caption)
                    .foregroundStyle(Color.meetupActionGreen)
                    .padding(.top, 4)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: .rect(cornerRadius: 24))
            .shadow(color: Color.meetupInk.opacity(0.08), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private var exploreSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Empieza explorando")
                .font(.title3.bold())
                .foregroundStyle(Color.meetupInk)

            HStack(spacing: 12) {
                HomeExploreCard(
                    title: "Explorar juegos",
                    subtitle: "Encuentra tu favorito",
                    symbol: "die.face.5",
                    tint: .libraryAccent,
                    action: onOpenGames
                )
                HomeExploreCard(
                    title: "Ver quedadas",
                    subtitle: "Hay sitio en la mesa",
                    symbol: "person.3",
                    tint: .profileAmber,
                    action: onOpenMeetups
                )
            }
        }
    }

    private var guestInfo: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("¿Te gusta jugar en buena compañía?")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.meetupInk)
            Text("Explora libremente y accede a tu perfil cuando quieras unirte a una mesa.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: .rect(cornerRadius: 18))
    }
}

#Preview {
    let host = MeetupSampleData.host
    let meetup = Meetup(
        id: UUID(),
        title: "Catan: nuevos jugadores",
        description: nil,
        startsAt: .now.addingTimeInterval(86_400),
        location: "La Guarida · Madrid centro",
        capacity: 4,
        game: "Catan",
        host: host,
        participants: [host]
    )
    NavigationStack {
        GuestHomeView()
            .environment(MeetupsVM(meetups: [meetup]))
    }
}
