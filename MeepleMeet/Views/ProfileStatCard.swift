//
//  ProfileStatCard.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 30/11/2026.
//

import SwiftUI

struct ProfileSectionHeading: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(Color.primary.opacity(0.88))
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct ProfileStatCard: View {
    let title: String
    let value: String?
    let symbol: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: symbol)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 42, height: 42)
                    .background(tint.opacity(0.11), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                Text(value ?? "—")
                    .font(.title.bold())
                    .foregroundStyle(tint)
                    .contentTransition(.numericText())
                Text(title)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 142, alignment: .leading)
            .padding(16)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color(uiColor: .separator).opacity(0.16), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityHint("Abre \(title.lowercased())")
    }
}


#Preview("Estadísticas del perfil") {
    HStack(spacing: 12) {
        ProfileStatCard(
            title: "En tu ludoteca",
            value: "12",
            symbol: "books.vertical.fill",
            tint: .profileForest,
            action: {}
        )
        ProfileStatCard(
            title: "Por descubrir",
            value: "8",
            symbol: "sparkles",
            tint: .profileAmber,
            action: {}
        )
    }
    .padding()
    .background(Color(uiColor: .systemGroupedBackground))
}
