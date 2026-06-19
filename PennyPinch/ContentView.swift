//
//  ContentView.swift
//  PennyPinch
//
//  Created by Felix Schmetz on 18/06/2026.
//

import SwiftUI

struct ContentView: View {
    @Environment(BudgetStore.self) private var store

    var body: some View {
        if store.budget == nil {
            SetupView()
        } else {
            DashboardView()
        }
    }
}

#Preview {
    let store = BudgetStore()
    ContentView()
        .environment(store)
}
