//
//  CreateMeetupVM.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 02/12/2026.
//

import Foundation
import Observation

@Observable @MainActor
final class CreateMeetupVM {
    var title = ""
    var game = ""
    var date = Calendar.current.date(byAdding: .day, value: 5, to: .now) ?? .now
    var location = ""
    var capacity = 4

    let capacities = [2, 3, 4, 5, 6]
}
