//
//  PetModels.swift
//  Branddd
//
//  Created by Brandon Nathan Haliman on 27/03/26.
//
// ─────────────────────────────────────────────
// This file is the "source of truth" for all shared data types.
// We put enums and shared state here so every other file can
// import and use them without repeating definitions.
// ─────────────────────────────────────────────────────────────

import SwiftUI
import Combine



// ══════════════════════════════════════════════════════════════
// MARK: – PetType
// ══════════════════════════════════════════════════════════════
// An `enum` is a type with a fixed list of named cases.
// We use it here because a pet can ONLY ever be one of these 5.
// `String` rawValue lets us use the case name directly as the
// image filename  →  PetType.cat.rawValue == "cat"

enum PetType: String, CaseIterable, Identifiable {
    case duck     = "duck"
    case cat      = "cat"
    case dog      = "dog"
    case hamster  = "hamster"
    case bunny    = "bunny"

    // `Identifiable` requires an `id` property.
    // SwiftUI uses this when looping over a list so it can
    // track which item is which (like a unique name tag).
    var id: String { rawValue }

    // A friendly display name shown in the UI picker.
    var displayName: String {
        switch self {
        case .duck:    return "🦆 Duck"
        case .cat:     return "🐱 Cat"
        case .dog:     return "🐶 Dog"
        case .hamster: return "🐹 Hamster"
        case .bunny:   return "🐰 Bunny"
        }
    }

    // The emoji shown in the tab / selector buttons.
    var emoji: String {
        switch self {
        case .duck:    return "🦆"
        case .cat:     return "🐱"
        case .dog:     return "🐶"
        case .hamster: return "🐹"
        case .bunny:   return "🐰"
        }
    }

    // Returns the image name for a specific animation frame (0–3).
    // When you add PNGs to Assets.xcassets, name them like:
    //   cat_0, cat_1, cat_2, cat_3
    //   duck_0, duck_1 … etc.
    func frameName(_ frame: Int) -> String {
        return "\(rawValue)_\(frame)"
    }
}

struct SpriteConfig {
    let imageName:   String     // Asset name
    let totalFrames: Int        // How many frames in the strip
    let frameWidth:  CGFloat    // Width of ONE frame in pixels
    let frameHeight: CGFloat    // Height of the strip
    let fps:         Double     // Frames per second (speed of animation)

    // Convenience: total width of the full strip image
    var totalWidth: CGFloat {
        frameWidth * CGFloat(totalFrames)
    }
}

// ─────────────────────────────────────────────────────────────
// Each case returns its own SpriteConfig.
// To add a new animal: just add a new case and fill in its numbers.

extension PetType {
    var spriteConfig: SpriteConfig {
        switch self {
        case .cat:
            return SpriteConfig(
                imageName:   "cat",
                totalFrames: 10,
                frameWidth:  32,
                frameHeight: 32,
                fps:         5
            )
        case .dog:
            return SpriteConfig(
                imageName:   "dog",
                totalFrames: 8,      // ← change per animal
                frameWidth:  48,
                frameHeight: 32,
                fps:         6
            )
        case .duck:
            return SpriteConfig(
                imageName:   "duck",
                totalFrames: 4,
                frameWidth:  48,
                frameHeight: 48,
                fps:         3
            )
        case .hamster:
            return SpriteConfig(
                imageName:   "hamster",
                totalFrames: 7,
                frameWidth:  48,
                frameHeight: 48,
                fps:         6
            )
        case .bunny:
            return SpriteConfig(
                imageName:   "bunny",
                totalFrames: 5,
                frameWidth:  55,
                frameHeight: 55,
                fps:         4
            )
        }
    }
}

// ─────────────────────────────────────────────────────────────
// PixelPetView.swift  (your original, now made reusable)
// ─────────────────────────────────────────────────────────────

struct PixelPetView: View {

    // The ONLY thing this view needs from outside is the config.
    // Swap the config → completely different animal. Same view.
    let config: SpriteConfig

    // How big to display it on screen (scale up from 32px)
    var displaySize: CGFloat = 150

    @State private var currentFrame = 0

    // Build the timer from the config's fps value
    // 1.0 / fps = seconds per frame
    // e.g. 10fps → 0.1 seconds per frame
    var timer: Publishers.Autoconnect<Timer.TimerPublisher> {
        Timer.publish(every: 1.0 / config.fps,
                      on: .main,
                      in: .common)
             .autoconnect()
    }

    var body: some View {
        Rectangle()
            .fill(.clear)
            .frame(width: config.frameWidth,
                   height: config.frameHeight)
            .overlay(
                Image(config.imageName)
                    .resizable()
                    .interpolation(.none)   // keeps pixels crisp
                    .frame(width:  config.totalWidth,
                           height: config.frameHeight,
                           alignment: .leading)
                    .offset(x: -CGFloat(currentFrame) * config.frameWidth),
                alignment: .leading
            )
            .clipped()
            // Scale up to displaySize — 32px → 150px on screen
            .scaleEffect(displaySize / config.frameWidth)
            .frame(width: displaySize, height: displaySize)
            .onReceive(timer) { _ in
                currentFrame = (currentFrame + 1) % config.totalFrames
            }
            // Reset to frame 0 when the pet changes
            // so you don't start mid-animation
            .onChange(of: config.imageName) { _, _ in
                currentFrame = 0
            }
    }
}


// ══════════════════════════════════════════════════════════════
// MARK: – AuraColor
// ══════════════════════════════════════════════════════════════
// Another enum — this time for the 5 mood aura colours.
// We store a SwiftUI `Color` as a computed property.

enum AuraColor: String, CaseIterable, Identifiable {
    case pink    = "Pink"
    case blue    = "Blue"
    case yellow  = "Yellow"
    case green   = "Green"
    case purple  = "Purple"

    var id: String { rawValue }

    // The actual Color value used when drawing the glow circle.
    var color: Color {
        switch self {
        case .pink:   return Color(red: 1.00, green: 0.64, blue: 0.74).opacity(0.60)  // Peachy Pink
        case .blue:   return Color(red: 0.64, green: 0.80, blue: 1.00).opacity(0.55)  // Marshmallow Blue
        case .yellow: return Color(red: 1.00, green: 0.95, blue: 0.78).opacity(0.60)  // Warm Cream
        case .green:  return Color(red: 0.64, green: 0.93, blue: 0.80).opacity(0.55)  // Mint Green
        case .purple: return Color(red: 0.78, green: 0.70, blue: 1.00).opacity(0.55)  // Soft Lilac
        }
    }

    // The solid swatch colour shown in the colour picker row.
    var swatchColor: Color {
        switch self {
        case .pink:   return Color(red: 1.00, green: 0.64, blue: 0.74)
        case .blue:   return Color(red: 0.64, green: 0.80, blue: 1.00)
        case .yellow: return Color(red: 1.00, green: 0.95, blue: 0.78)
        case .green:  return Color(red: 0.64, green: 0.93, blue: 0.80)
        case .purple: return Color(red: 0.78, green: 0.70, blue: 1.00)
        }
    }
}



// ══════════════════════════════════════════════════════════════
// MARK: – AppState
// ══════════════════════════════════════════════════════════════
// `ObservableObject` is a class whose `@Published` properties
// automatically tell SwiftUI "hey, something changed — redraw!"
//
// We keep ALL shared state here so HomeView, StyleView, and
// MemoriesView always see the same values. If we stored state
// separately in each view they'd get out of sync.
//
// Think of AppState like a shared whiteboard every view reads
// from and writes to.
//
// ⚠️  NOTE: AppState is NOT added to the Widget Extension target.
//     The extension only needs PetActivityAttributes (above).
//     AppState uses SwiftUI + Combine which are heavy frameworks
//     the tiny widget process doesn't need.

class AppState: ObservableObject {

    // @Published means: "when this changes, update every view
    // that is watching this object."

    @Published var selectedPet: PetType      = .cat
    @Published var auraColor: AuraColor      = .pink
    @Published var greetingIndex: Int        = 0
    @Published var showExcitement: Bool      = false
    @Published var hungerLevel: HungerLevel = .hungry
    @Published var currentPetReaction: PetReaction? = nil

    // All 5 possible greetings.
    let greetings: [String] = [
        "Hey there, pet parent! 🌟",
        "Your buddy missed you! 💕",
        "Ready for some cuddles? 🥰",
        "Happiness is a happy pet! ☀️",
        "Welcome home, human! 🏠"
    ]

    // Convenience: the currently visible greeting string.
    var currentGreeting: String {
        greetings[greetingIndex]
    }

    // Call this whenever you want a fresh random greeting.
    func randomiseGreeting() {
        greetingIndex = Int.random(in: 0..<greetings.count)
    }
}
