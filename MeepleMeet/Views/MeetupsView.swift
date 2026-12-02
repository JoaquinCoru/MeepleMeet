//
//  MeetupsView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 31/10/2026.
//

import SwiftUI

struct MeetupsView: View {
    @State private var isShowingCreateMeetup = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Quedadas")
                            .font(.largeTitle.bold())
                            .foregroundStyle(Color.meetupInk)
                        Text("Mesas abiertas para nuevos jugadores.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 12)

                    ContentUnavailableView {
                        Label("Aún no hay quedadas", systemImage: "person.3")
                    } description: {
                        Text("Cuando haya partidas abiertas cerca de ti, aparecerán aquí.")
                    }
                    .frame(maxWidth: .infinity, minHeight: 300)
                }
                .padding(.horizontal, 20)
            }
        }
        .background(Color.meetupCanvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button {
                isShowingCreateMeetup = true
            } label: {
                Label("Crear una quedada", systemImage: "plus")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .foregroundStyle(.white)
                    .background(Color.meetupActionGreen, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .background(Color.meetupCanvas)
        }
        .sheet(isPresented: $isShowingCreateMeetup) {
            CreateMeetupView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .navigationTitle("Quedadas")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        MeetupsView()
    }
}
