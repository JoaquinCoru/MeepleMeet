//
//  DataState.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 26/11/2026.
//

enum DataState<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(String)
}
