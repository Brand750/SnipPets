//
//  HomeView.swift
//  Branddd
//
//  Created by Brandon Nathan Haliman on 27/03/26.
////
//  HomeView.swift
//  Branddd
//
//  ─────────────────────────────────────────────────────────────
//  STEP 3 OF 4 — Updated HomeView
//
//  Changes from original:
//  ✅ Feed button now tracks hunger: Hungry → Medium → Full
//  ✅ Full pet cannot be fed (button is disabled + greyed out)
//  ✅ Pet button now shows a random cute reaction (not just 💖)
//  ✅ Both buttons play sound effects
//  ✅ A hunger bar shows the pet's fullness
//  ✅ A caption briefly appears describing the pet's reaction
//
//  HOW THE DATA FLOWS:
//  AppState (source of truth)
//      ↓ hungerLevel  ←── feed() changes it
//      ↓ petReaction  ←── pet() changes it
//      ↓ showExcitement ← still used for the floating emoji
//  HomeView reads AppState and passes data DOWN to sub-views.
//  ─────────────────────────────────────────────────────────────

import SwiftUI

struct HomeView: View {

    @EnvironmentObject var appState: AppState

    // Local state just for showing the pet reaction caption.
    // It's LOCAL (not in AppState) because only HomeView needs it.
    @State private var showCaption: Bool   = false
    @State private var captionText: String = ""

    var body: some View {
        ZStack {

            // ── Background ────────────────────────────────────
            LinearGradient(
                colors: [Color(.systemBackground), Color(.systemGray6)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {

                // ── Greeting ──────────────────────────────────
                GreetingBanner(text: appState.currentGreeting)
                    .padding(.top, 24)

                // ── Hunger Bar ────────────────────────────────
                // Shows how full the pet is, right below the greeting.
                HungerBarView(hungerLevel: appState.hungerLevel)
                    .padding(.top, 16)
                    .padding(.horizontal, 40)

                Spacer()

                // ── Pet Stage ─────────────────────────────────
                PetStage(
                    petType:    appState.selectedPet,
                    auraColor:  appState.auraColor.color,
                    showEffect: $appState.showExcitement,
                    reaction:   appState.currentPetReaction   // NEW: pass reaction
                )

                // ── Reaction Caption ──────────────────────────
                // A short fun line that appears briefly after tapping.
                // `opacity` fades it in/out based on `showCaption`.
                Text(captionText)
                    .font(.callout)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                    .padding(.top, 8)
                    .opacity(showCaption ? 1 : 0)
                    .animation(.easeInOut(duration: 0.3), value: showCaption)
                    .frame(height: 24)   // fixed height prevents layout shift

                Spacer()

                // ── Action Buttons ────────────────────────────
                HStack(spacing: 20) {

                    // FEED BUTTON
                    // ── What's new: label, colour, and disabled state
                    //    come directly from the hungerLevel enum.
                    FeedButton(
                        hungerLevel: appState.hungerLevel
                    ) {
                        handleFeed()
                    }

                    // PET BUTTON
                    // ── What's new: always enabled, always shows a
                    //    random reaction from PetReaction enum.
                    PetActionButton {
                        handlePet()
                    }
                }
                .padding(.bottom, 36)
            }
        }
        .onAppear {
            appState.randomiseGreeting()
        }
    }

    // ── handleFeed() ──────────────────────────────────────────
    // Called when the Feed button is tapped.
    // 1. Check if the pet CAN be fed (not full)
    // 2. Play a sound
    // 3. Show the floating effect
    // 4. Advance the hunger level
    // 5. Show a caption briefly
    private func handleFeed() {

        // If already full → play a "full" sound and show a note.
        // The button is disabled so this is a safety net.
        guard appState.hungerLevel.canFeed else {
            SoundManager.shared.playFullSound()
            showReactionCaption(appState.hungerLevel.feedReaction)
            return
        }

        // Play feed sound 🔊
        SoundManager.shared.playFeedSound()

        // Show the floating heart effect
        if !appState.showExcitement {
            appState.showExcitement = true
        }

        // Show the caption (e.g. "😋 Nom nom nom!")
        showReactionCaption(appState.hungerLevel.feedReaction)

        // Advance the hunger level (Hungry → Medium → Full)
        appState.hungerLevel = appState.hungerLevel.afterFeeding
    }

    // ── handlePet() ───────────────────────────────────────────
    // Called when the Pet button is tapped.
    // 1. Pick a random reaction
    // 2. Play a sound
    // 3. Show the floating emoji for that reaction
    // 4. Show a caption
    private func handlePet() {

        // Pick a new random reaction from PetReaction.allCases
        let reaction = PetReaction.random()

        // Store it in AppState so PetStage can read it
        appState.currentPetReaction = reaction

        // Play pet sound 🔊
        SoundManager.shared.playPetSound()

        // Trigger the floating emoji animation
        if !appState.showExcitement {
            appState.showExcitement = true
        }

        // Show the reaction caption (e.g. "Loves you!")
        showReactionCaption(reaction.caption)
    }

    // ── showReactionCaption(_:) ───────────────────────────────
    // Helper: shows a caption for 1.5 seconds, then hides it.
    // `DispatchQueue.main.asyncAfter` means "run this code after
    // X seconds, on the main thread (the UI thread)."
    private func showReactionCaption(_ text: String) {
        captionText = text
        showCaption = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            showCaption = false
        }
    }
}


// ─────────────────────────────────────────────────────────────
// MARK: – HungerBarView
// ─────────────────────────────────────────────────────────────
// A progress bar that fills based on the pet's hunger level.
// Green when full, orange when medium, red when hungry.

private struct HungerBarView: View {
    let hungerLevel: HungerLevel

    // Bar colour changes with hunger level
    var barColor: Color {
        switch hungerLevel {
        case .hungry: return .red
        case .medium: return .orange
        case .full:   return .green
        }
    }

    var body: some View {
        VStack(spacing: 4) {

            // Label row: "🍖 Hunger" on left, status on right
            HStack {
                Label("Hunger", systemImage: "fork.knife")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(hungerLevel.rawValue)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(barColor)
            }

            // The actual bar
            GeometryReader { geo in
                // Background track (grey)
                Capsule()
                    .fill(Color(.systemGray5))
                    .frame(height: 8)
                    .overlay(alignment: .leading) {
                        // Filled portion — width is a fraction of the bar's total width
                        Capsule()
                            .fill(barColor)
                            .frame(
                                width: geo.size.width * hungerLevel.barFill,
                                height: 8
                            )
                            // Smoothly animate when hunger level changes
                            .animation(.easeInOut(duration: 0.4), value: hungerLevel.barFill)
                    }
            }
            .frame(height: 8)
        }
    }
}


// ─────────────────────────────────────────────────────────────
// MARK: – FeedButton
// ─────────────────────────────────────────────────────────────
// The Feed button. Its appearance comes entirely from HungerLevel.
// When the pet is full, it's greyed out and tapping does nothing.

private struct FeedButton: View {
    let hungerLevel: HungerLevel
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(hungerLevel.buttonLabel)
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 13)
                .background(
                    Capsule()
                        // Colour comes from HungerLevel.buttonColor
                        .fill(hungerLevel.buttonColor)
                        .shadow(
                            color: hungerLevel.buttonColor.opacity(0.4),
                            radius: 8, y: 4
                        )
                )
        }
        .buttonStyle(.plain)
        // When full, the button is visually "dimmed" and non-interactive
        .disabled(!hungerLevel.canFeed)
        .opacity(hungerLevel.canFeed ? 1.0 : 0.6)
        // Smoothly animate colour/opacity changes
        .animation(.easeInOut(duration: 0.3), value: hungerLevel)
    }
}


// ─────────────────────────────────────────────────────────────
// MARK: – PetActionButton
// ─────────────────────────────────────────────────────────────
// The "Pet" button. Always enabled. Simple and clean.

private struct PetActionButton: View {
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text("Pet 🤚")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 13)
                .background(
                    Capsule()
                        .fill(Color.accentColor)
                        .shadow(color: Color.accentColor.opacity(0.4), radius: 8, y: 4)
                )
        }
        .buttonStyle(.plain)
    }
}


// ─────────────────────────────────────────────────────────────
// MARK: – GreetingBanner (unchanged from original)
// ─────────────────────────────────────────────────────────────

private struct GreetingBanner: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.custom("Fredoka", size:24))
            .fontWeight(.semibold)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(Color(.systemBackground).opacity(0.85))
                    .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
            )
            .transition(.opacity.combined(with: .move(edge: .top)))
            .id(text)
            .animation(.easeOut(duration: 0.4), value: text)
    }
}


// ─────────────────────────────────────────────────────────────
// MARK: – PetStage (updated to accept reaction)
// ─────────────────────────────────────────────────────────────
// Now accepts a `reaction: PetReaction?` parameter.
// When a reaction exists, its emoji floats up instead of just 💖.

private struct PetStage: View {
    @EnvironmentObject private var appState: AppState
    let petType:    PetType
    let auraColor:  Color
    @Binding var showEffect: Bool
    let reaction:   PetReaction?    // nil = use default 💖

    var body: some View {
        ZStack {
            // 1. Aura glow
            AuraView(color: auraColor)

            // 2. Pet sprite animation
            PixelPetView(
                config:      appState.selectedPet.spriteConfig,
                displaySize: 150
            )

            // 3. Floating effect — now uses PetReaction emoji
            VStack {
                HStack {
                    Spacer()
                    // Pass the reaction's emoji (or default 💖) to the effect
                    ExcitementEffectView(
                        isShowing: $showEffect,
                        emoji: reaction?.display ?? "💖"   // nil-coalescing: if nil use 💖
                    )
                    .offset(x: -10, y: 10)
                }
                Spacer()
            }
            .frame(width: 180, height: 180)
        }
    }
}


// ─────────────────────────────────────────────────────────────
// MARK: – Preview
// ─────────────────────────────────────────────────────────────

#Preview {
    HomeView()
        .environmentObject(AppState())
}
