//
//  AuthenticatedHomeView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 16/12/2026.
//

import SwiftUI

struct AuthenticatedHomeView: View {
    var nextMeetup: Meetup?
    var onOpenGames: () -> Void = {}
    var onOpenMeetups: () -> Void = {}
    var onOpenMeetup: (UUID) -> Void = { _ in }
    var onOpenLibrary: () -> Void = {}
    var onRequestLogin: () -> Void = {}

    @Environment(AuthVM.self) private var authViewModel
    @Environment(LibraryVM.self) private var libraryViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                greeting
                if let nextMeetup {
                    nextMeetupCard(nextMeetup)
                }
                exploreSection
                featuredGameSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .background(Color.meetupCanvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task(id: authenticatedUserID) {
            if let authenticatedUserID {
                await libraryViewModel.loadLatestGame(for: authenticatedUserID)
            }
        }
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("MEEPLEMEET")
                .font(.caption.weight(.semibold))
                .tracking(1.2)
                .foregroundStyle(.secondary)

            Text("¡Hola, \(userName)! 👋")
                .font(.largeTitle.bold())
                .foregroundStyle(Color.meetupInk)
                .minimumScaleFactor(0.8)
                .lineLimit(1)

            Text("¿A qué jugamos hoy?")
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func nextMeetupCard(_ meetup: Meetup) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("TU PRÓXIMA QUEDADA")
                    .font(.caption.weight(.bold))
                    .tracking(0.8)
                    .foregroundStyle(Color.meetupActionGreen)
                Spacer()
                Text(meetup.startsAt.formatted(
                    .dateTime.weekday(.abbreviated).day().locale(Locale(identifier: "es_ES"))
                ).uppercased())
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.meetupActionGreen)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(Color.meetupActionGreen.opacity(0.12), in: Capsule())
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(meetup.title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.meetupInk)
                Label(
                    "\(meetup.startsAt.formatted(.dateTime.hour().minute().locale(Locale(identifier: "es_ES")))) · \(meetup.location)",
                    systemImage: "mappin.and.ellipse"
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                Label("\(meetup.participants.count) de \(meetup.capacity) jugadores", systemImage: "person.2")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Button {
                onOpenMeetup(meetup.id)
            } label: {
                HStack {
                    Text("Ver quedada")
                    Image(systemName: "arrow.right")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .frame(height: 44)
                .background(Color.meetupActionGreen, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.meetupFieldBorder, lineWidth: 1)
        }
    }

    private var exploreSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Explora MeepleMeet")
                .font(.title3.bold())
                .foregroundStyle(Color.meetupInk)

            HStack(spacing: 12) {
                exploreCard(
                    title: "Descubrir juegos",
                    subtitle: "Encuentra tu próxima partida",
                    symbol: "die.face.5",
                    tint: Color.libraryAccent,
                    action: onOpenGames
                )
                exploreCard(
                    title: "Buscar quedadas",
                    subtitle: "Hay sitio en la mesa",
                    symbol: "person.3",
                    tint: Color.profileAmber,
                    action: onOpenMeetups
                )
            }
        }
    }

    private func exploreCard(
        title: String,
        subtitle: String,
        symbol: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 9) {
                Image(systemName: symbol)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(tint)
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.8), in: Circle())

                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.meetupInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, minHeight: 116, alignment: .leading)
            .padding(14)
            .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var featuredGameSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Para sacar a mesa")
                    .font(.title3.bold())
                    .foregroundStyle(Color.meetupInk)
                Spacer()
                Button("Ver ludoteca", action: onOpenLibrary)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.meetupActionGreen)
            }

            switch libraryViewModel.latestGameState {
            case .idle, .loading:
                ProgressView("Cargando tu ludoteca…")
                    .frame(maxWidth: .infinity)
                    .padding(16)
            case .failed(let message):
                VStack(alignment: .leading, spacing: 8) {
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Button("Reintentar") {
                        if let authenticatedUserID {
                            Task { await libraryViewModel.loadLatestGame(for: authenticatedUserID) }
                        }
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.meetupActionGreen)
                }
                .padding(16)
            case .loaded(let featuredGame):
                featuredGameContent(featuredGame)
            }
        }
    }

    @ViewBuilder
    private func featuredGameContent(_ featuredGame: GameCatalogItem?) -> some View {
        if let featuredGame {
            NavigationLink {
                GameDetailView(
                    game: featuredGame,
                    onSearchMeetups: onOpenMeetups,
                    onRequestLogin: onRequestLogin
                )
                .toolbar(.visible, for: .navigationBar)
            } label: {
                HStack(spacing: 14) {
                    featuredGameImage(featuredGame)

                    VStack(alignment: .leading, spacing: 5) {
                        Text(featuredGame.title)
                            .font(.headline)
                            .foregroundStyle(Color.meetupInk)
                        Text(featuredGame.detailsLabel ?? "En tu ludoteca")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let duration = featuredGame.durationLabel {
                            Text("En tu ludoteca · \(duration)")
                                .font(.caption)
                                .foregroundStyle(Color.meetupActionGreen)
                        }
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .accessibilityHidden(true)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Color.meetupFieldBorder, lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text("Tu ludoteca empieza aquí")
                    .font(.headline)
                    .foregroundStyle(Color.meetupInk)
                Text("Añade tu primer juego y descubre quién puede llevarlo a la mesa.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Button("Explorar juegos", action: onOpenGames)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.meetupActionGreen)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }

    private func featuredGameImage(_ game: GameCatalogItem) -> some View {
        AsyncImage(url: game.imageURL) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .scaledToFill()
            } else {
                Text(game.placeholderEmoji ?? "🎲")
                    .font(.largeTitle)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.libraryAccent.opacity(0.12))
            }
        }
        .frame(width: 68, height: 76)
        .clipShape(.rect(cornerRadius: 16))
        .accessibilityLabel("Imagen de \(game.title)")
    }

    private var authenticatedUserID: UUID? {
        guard case .authenticated(let user) = authViewModel.state else { return nil }
        return user.id
    }

    private var userName: String {
        guard case .authenticated(let user) = authViewModel.state else { return "jugador" }
        return user.name.components(separatedBy: " ").first ?? user.name
    }
}

#Preview(traits: .gamesSampleData) {
    NavigationStack {
        AuthenticatedHomeView(nextMeetup: MeetupSampleData.meetups.first)
    }
}
