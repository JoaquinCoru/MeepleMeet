//
//  PlayerProfileCard.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 30/11/2026.
//

import SwiftUI

struct PlayerProfileCard: View {
    let user: AuthenticatedUser

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(spacing: 16) {
                ZStack(alignment: .bottomTrailing) {
                    Circle()
                        .fill(.playerAvatarCream)
                        .frame(width: 82, height: 82)
                        .overlay {
                            Text(initials)
                                .font(.system(size: 27, weight: .bold, design: .rounded))
                                .foregroundStyle(.playerInitialsGreen)
                        }
                    Circle()
                        .fill(.playerStatusGreen)
                        .frame(width: 21, height: 21)
                        .overlay(Circle().stroke(.playerForestDark, lineWidth: 4))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("JUGADOR · NIVEL 1")
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .foregroundStyle(Color.white.opacity(0.72))
                    Text(user.name)
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(user.email)
                        .font(.subheadline)
                        .foregroundStyle(Color.white.opacity(0.82))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 8) {
                Image(systemName: "sparkle")
                Text("Perfil de jugador")
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 15)
            .padding(.vertical, 10)
            .background(Color.white.opacity(0.14), in: Capsule())

            Text("Tu próxima gran partida empieza aquí")
                .font(.footnote)
                .foregroundStyle(Color.white.opacity(0.78))
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(LinearGradient(
                    colors: [.playerForestDark, .playerForestLight],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .overlay(alignment: .topTrailing) {
                    Circle()
                        .fill(.white.opacity(0.06))
                        .frame(width: 145, height: 145)
                        .offset(x: 46, y: -58)
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                }
        }
    }

    private var initials: String {
        let parts = user.name.split(whereSeparator: \.isWhitespace)
        let letters = parts.prefix(2).compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }
}

#Preview("Ficha de jugador") {
    PlayerProfileCard(user: AuthenticatedUser(
        id: UUID(),
        name: "Alex Demo",
        email: "alex@example.com"
    ))
    .padding()
    .background(Color(uiColor: .systemGroupedBackground))
}
