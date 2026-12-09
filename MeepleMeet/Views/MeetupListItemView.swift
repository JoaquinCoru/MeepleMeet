//
//  MeetupListItemView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 05/12/2026.
//

import SwiftUI

struct MeetupListItemView: View {
    let meetup: Meetup
    var onSelect: (() -> Void)? = nil

    var body: some View {
        Group {
            if let onSelect {
                Button(action: onSelect) { cardContent }
                    .buttonStyle(.plain)
            } else {
                cardContent
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.meetupFieldBorder, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center) {
                Text(meetup.availablePlaces == 0 ? "Completa" : "\(meetup.availablePlaces) \(meetup.availablePlaces == 1 ? "plaza libre" : "plazas libres")")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(meetup.availablePlaces == 0 ? Color.meetupUnselected : Color.meetupActionGreen)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(meetup.availablePlaces == 0 ? Color.meetupUnselected.opacity(0.16) : Color.meetupActionGreen.opacity(0.13), in: Capsule())

                Spacer()

                Label("\(meetup.participants.count)/\(meetup.capacity)", systemImage: "person.2")
                    .font(.subheadline)
                    .foregroundStyle(Color.black)
                    .labelStyle(.titleAndIcon)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(meetup.title)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.meetupInk)
                    .fixedSize(horizontal: false, vertical: true)
                Text(meetup.game)
                    .font(.body)
                    .foregroundStyle(Color.libraryAccent)
            }

            VStack(alignment: .leading, spacing: 12) {
                detailRow("calendar", text: meetup.startsAt.formatted(.dateTime.day().month(.abbreviated).hour().minute().locale(Locale(identifier: "es_ES"))))
                HStack(spacing: 10) {
                    Image(systemName: "mappin.circle")
                        .font(.body)
                    Text(meetup.location)
                        .font(.body)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    if onSelect != nil {
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.medium))
                            .accessibilityHidden(true)
                    }
                }
                .foregroundStyle(Color.gray)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func detailRow(_ symbol: String, text: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.body)
            .foregroundStyle(Color.gray)
    }
}

#Preview("Quedada disponible") {
    MeetupListItemView(meetup: Meetup(
        id: UUID(),
        title: "Partida de Catan en Getafe",
        description: nil,
        startsAt: Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 7, hour: 17)) ?? .now,
        location: "Getafe · Centro",
        capacity: 4,
        game: "Catan",
        host: MeetupUser(id: UUID(), name: "Joaquín", email: "joaquin@example.com"),
        participants: [
            MeetupUser(id: UUID(), name: "Joaquín", email: "joaquin@example.com"),
            MeetupUser(id: UUID(), name: "Ana", email: "ana@example.com"),
            MeetupUser(id: UUID(), name: "Luis", email: "luis@example.com")
        ]
    ), onSelect: {})
    .padding()
    .background(Color.meetupCanvas)
}
