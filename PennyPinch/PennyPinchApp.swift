//
//  PennyPinchApp.swift
//  PennyPinch
//
//  Created by Felix Schmetz on 18/06/2026.
//

import SwiftUI

@main
struct PennyPinchApp: App {
    @State private var store = BudgetStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .preferredColorScheme(.dark)
        }
    }
}
