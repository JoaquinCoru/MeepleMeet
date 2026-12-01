//
//  ProfileQuickAccessRow.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 30/11/2026.
//

import SwiftUI

struct ProfileQuickAccessRow: View {
    let title: String
    let subtitle: String
    let symbol: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 54, height: 54)
                    .background(tint.opacity(0.11), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 6)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color(uiColor: .separator).opacity(0.16), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

#Preview("Accesos rápidos") {
    VStack(spacing: 10) {
        ProfileQuickAccessRow(
            title: "Mi ludoteca",
            subtitle: "Consulta y organiza tus juegos",
            symbol: "books.vertical.fill",
            tint: .profileForest,
            action: {}
        )
        ProfileQuickAccessRow(
            title: "Explorar juegos",
            subtitle: "Encuentra tu próxima partida",
            symbol: "die.face.5.fill",
            tint: .profileAmber,
            action: {}
        )
    }
    .padding()
    .background(Color(uiColor: .systemGroupedBackground))
}
