//
//  GuestHomeView.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 17/12/2026.
//

import SwiftUI

struct GuestHomeView: View {
    var body: some View {
        Color.meetupCanvas
            .ignoresSafeArea()
            .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        GuestHomeView()
    }
}
