//
//  CreateMeetupView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 02/12/2026.
//

import SwiftUI

struct CreateMeetupView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var vm = CreateMeetupVM()
    var onCreated: () -> Void = {}

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Organiza una partida")
                            .font(.title.weight(.bold))
                            .foregroundStyle(Color.meetupInk)
                        Text("Crea un plan y deja que otros jugadores se unan.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 8)

                    VStack(alignment: .leading, spacing: 17) {
                        labeledField("Nombre de la quedada") {
                            TextField("Ej. Tarde de juegos en Getafe", text: $vm.title)
                                .textInputAutocapitalization(.sentences)
                        }

                        labeledField("Juego principal") {
                            TextField("Ej. Catan", text: $vm.game)
                                .textInputAutocapitalization(.words)
                        }

                        labeledField("Fecha y hora") {
                            DatePicker("Fecha y hora", selection: $vm.date, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                                .labelsHidden()
                                .datePickerStyle(.compact)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        labeledField("Lugar o zona") {
                            TextField("Ej. Getafe · Centro", text: $vm.location)
                                .textInputAutocapitalization(.words)
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Máximo de participantes")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                            HStack(spacing: 0) {
                                ForEach(vm.capacities, id: \.self) { value in
                                    Button {
                                        vm.capacity = value
                                    } label: {
                                        HStack(spacing: 7) {
                                            Image(systemName: vm.capacity == value ? "largecircle.fill.circle" : "circle")
                                                .font(.title3)
                                                .foregroundStyle(vm.capacity == value ? Color.meetupActionGreen : Color.meetupUnselected)
                                            Text("\(value)")
                                                .font(.body.weight(.medium))
                                                .foregroundStyle(.primary)
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("\(value) participantes")
                                    .accessibilityAddTraits(vm.capacity == value ? .isSelected : [])
                                }
                            }
                        }

                        Divider().padding(.top, 2)

                        VStack(alignment: .leading, spacing: 11) {
                            Text("Vista previa")
                                .font(.headline)
                                .foregroundStyle(Color.meetupInk)
                            previewCard
                        }

                        Button {
                            Task {
                                if await vm.createMeetup() {
                                    onCreated()
                                    dismiss()
                                }
                            }
                        } label: {
                            Group {
                                if vm.isSaving {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text("Publicar quedada")
                                        .font(.headline)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .foregroundStyle(.white)
                            .background(Color.meetupActionGreen, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .disabled(vm.isSaving || !vm.isValid)

                        if let errorMessage = vm.errorMessage {
                            Text("No se pudo publicar la quedada: \(errorMessage)")
                                .font(.footnote)
                                .foregroundStyle(.red)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(16)
                    .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                }
                .padding(.top, 10)
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
            .background(Color.meetupCanvas.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.meetupUnselected)
                            .frame(width: 36, height: 36)
                            .background(.white, in: Circle())
                            .overlay(Circle().stroke(Color.meetupFieldBorder, lineWidth: 1))
                    }
                    .accessibilityLabel("Cerrar")
                }
            }
        }
        .tint(Color.meetupActionGreen)
    }

    private func labeledField<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(label)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            content()
                .font(.body)
                .padding(.horizontal, 15)
                .frame(minHeight: 48)
                .background(.white, in: Capsule())
                .overlay(Capsule().stroke(Color.meetupFieldBorder, lineWidth: 1))
        }
    }

    private var previewCard: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(vm.game.isEmpty ? "Tu juego" : vm.game)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.meetupActionGreen)
            Text(vm.title.isEmpty ? "Tu nueva quedada" : vm.title)
                .font(.headline)
                .foregroundStyle(Color.meetupInk)
            Text("\(vm.date.formatted(date: .numeric, time: .shortened)) · \(vm.location.isEmpty ? "Añade un lugar" : vm.location)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Aforo máximo: \(vm.capacity) personas")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.meetupPreview, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

#Preview {
    CreateMeetupView()
}
