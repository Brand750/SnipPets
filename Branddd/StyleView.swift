//
//  StyleView.swift
//  Branddd
//
//  Created by Brandon Nathan Haliman on 27/03/26.
//
// StyleView.swift
// ─────────────────────────────────────────────────────────────
// Page 2 — customise your pet, aura colour
// ─────────────────────────────────────────────────────────────

import SwiftUI

struct StyleView: View {

    @EnvironmentObject var appState: AppState

    var body: some View {
        // `NavigationStack` gives us a navigation bar at the top
        // with a title. It's the standard iOS container for a
        // scrollable settings/style page.
        NavigationStack {
            // `ScrollView` + `LazyVStack` let the content scroll
            // if it's taller than the screen.
            ScrollView {
                LazyVStack(spacing: 24) {

                    // ── Section 1: Choose Your Pet ─────────────
                    SectionCard(title: "Choose Your Pet") {
                        PetPickerGrid()
                    }

                    // ── Section 2: Aura Colour ────────────────
                    SectionCard(title: "Pet Aura Colour") {
                        AuraColorPicker()
                    }

                }
                .padding(.horizontal, 16).padding(.vertical, 20)
            }
            .navigationTitle("Style")
            .background(Color(.systemBackground).ignoresSafeArea())
        }
    }
}


// ─────────────────────────────────────────────────────────────
// MARK: – SectionCard
// ─────────────────────────────────────────────────────────────
// A white rounded card with a title. Reused for every section.
// `@ViewBuilder` lets us pass in any SwiftUI view as `content`.
// This is the same trick SwiftUI itself uses for things like
// VStack { } — the trailing closure is the "content".

struct SectionCard<Content: View>: View {
    let title:   String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title3).bold()
                .foregroundColor(.primary)

            content
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemBackground))
        )
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}


// ─────────────────────────────────────────────────────────────
// MARK: – PetPickerGrid
// ─────────────────────────────────────────────────────────────
// A scrollable horizontal row of PetSelectorButtons.
// `PetType.allCases` gives us every case of the enum in order —
// no need to hardcode the list.

private struct PetPickerGrid: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                // `ForEach` loops over the array. `id: \.id` tells
                // SwiftUI which property makes each item unique
                // (for efficient re‑rendering).
                ForEach(PetType.allCases, id: \.id) { pet in
                    PetSelectorButton(
                        petType:    pet,
                        isSelected: appState.selectedPet == pet,
                        onTap: {
                            // Wrap in withAnimation so the selection
                            // highlight transitions smoothly.
                            withAnimation {
                                appState.selectedPet = pet
                            }
                        }
                    )
                }
            }
            .padding(.vertical, 6)   // a little breathing room
        }
    }
}


// ─────────────────────────────────────────────────────────────
// MARK: – AuraColorPicker
// ─────────────────────────────────────────────────────────────

private struct AuraColorPicker: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        HStack(spacing: 16) {
            ForEach(AuraColor.allCases, id: \.id) { aura in
                ColorSwatchButton(
                    auraColor:  aura,
                    isSelected: appState.auraColor == aura,
                    onTap: {
                        withAnimation {
                            appState.auraColor = aura
                        }
                    }
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }
}



#Preview {
    StyleView()
        .environmentObject(AppState())
}
