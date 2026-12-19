//
//  HomeExploreCard.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 19/12/2026.
//

import SwiftUI

struct HomeExploreCard: View {
    let title: String
    let subtitle: String
    let symbol: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 5) {
                Image(systemName: symbol)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(tint)
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.8), in: Circle())
                    .accessibilityHidden(true)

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
            .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
            .padding(14)
            .background(tint.opacity(0.12), in: .rect(cornerRadius: 22))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HomeExploreCard(
        title: "Explorar juegos",
        subtitle: "Encuentra tu favorito",
        symbol: "die.face.5",
        tint: .libraryAccent,
        action: {}
    )
    .padding()
    .background(Color.meetupCanvas)
}
