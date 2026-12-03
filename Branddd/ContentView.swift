//
//  ContentView.swift
//  Branddd
//
//  Created by Brandon Nathan Haliman on 26/03/26.
//

import SwiftUI

struct ContentView: View {

    // `@EnvironmentObject` reaches the AppState that was
    // injected in PetCompanionApp (see below).
    @EnvironmentObject var appState: AppState

    // Tracks which tab is currently selected.
    // `@State` is owned by this view; SwiftUI redraws whenever it changes.
    @State private var selectedTab: Int = 0

    var body: some View {
        // ── TabView ───────────────────────────────────────────
        // SwiftUI's built‑in container for a bottom tab bar.
        // Each child view becomes one tab. `selection` binds to
        // `selectedTab` so we always know which tab is active.
        TabView(selection: $selectedTab) {

            // ── Tab 1: Home ────────────────────────────────────
            HomeView()
                .tabItem {
                    // `Label` = icon + text underneath the tab bar icon.
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)   // a unique Int used by `selection`

            // ── Tab 2: Style ───────────────────────────────────
            StyleView()
                .tabItem {
                    Label("Customize", systemImage: "paintpalette.fill")
                }
                .tag(1)

            // ── Tab 3: Memories ────────────────────────────────
            MemoriesView()
                .tabItem {
                    Label("Memories", systemImage: "photo.fill")
                }
                .tag(2)
        }
        // Keep the accent colour consistent across all tabs.
        .accentColor(appState.auraColor.color)
    }
}
