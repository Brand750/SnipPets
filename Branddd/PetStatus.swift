//
//  PetStatus.swift
//  SnipPets
//
//  Created by Brandon Nathan Haliman on 01/04/26.
//
//  ─────────────────────────────────────────────────────────────
//  STEP 2 OF 4 — Pet State (Hunger + Pet Reaction)
//
//  What this file does:
//  Defines the "status" of your pet — how hungry it is and
//  what cute reaction to show when you pet it.
//
//  NEW CONCEPTS HERE:
//  • enum with computed properties
//  • A simple state machine (Hungry → Medium → Full)
//  ─────────────────────────────────────────────────────────────

import SwiftUI

// ══════════════════════════════════════════════════════════════
// MARK: – HungerLevel
// ══════════════════════════════════════════════════════════════
// An enum is a fixed list of named options.
// HungerLevel can ONLY be .hungry, .medium, or .full — nothing else.
// This prevents bugs where you'd use a raw number like 0, 1, 2
// and forget what each number means.

enum HungerLevel: String {

    case hungry = "Hungry"
    case medium = "Snacky"
    case full   = "Full"

    // ── emoji shown on the Feed button label ──────────────────
    // Instead of writing `if hungerLevel == .hungry { ... }` all
    // over your views, we put the logic HERE inside the enum.
    // That's called "encapsulation" — keeping related things together.
    var buttonLabel: String {
        switch self {
        case .hungry: return "Feed 🍖"
        case .medium: return "Feed 🍖"
        case .full:   return "Full! 🙅"   // disabled state label
        }
    }

    // ── colour tint for the Feed button ───────────────────────
    var buttonColor: Color {
        switch self {
        case .hungry: return .accentColor.opacity(1.2)
        case .medium: return .accentColor           // normal colour
        case .full:   return .gray                  // greyed out
        }
    }

    // ── what the pet says when you feed it ────────────────────
    var feedReaction: String {
        switch self {
        case .hungry: return "😋 Nom nom nom!"
        case .medium: return "🍖 Yummy, thanks!"
        case .full:   return "🙅 I'm stuffed!"
        }
    }

    // ── the NEXT hunger level after feeding ───────────────────
    // This is a "state machine" pattern.
    // Hungry → feed → Medium
    // Medium → feed → Full
    // Full   → feed → Full  (can't eat more!)
    var afterFeeding: HungerLevel {
        switch self {
        case .hungry: return .medium
        case .medium: return .full
        case .full:   return .full   // stays full
        }
    }

    // ── can we still feed? ────────────────────────────────────
    // A computed Bool (true/false) so the button can disable itself.
    var canFeed: Bool {
        return self != .full
    }

    // ── how much of the food bar is filled (0.0 to 1.0) ──────
    // We use this to draw the hunger progress bar in the UI.
    var barFill: Double {
        switch self {
        case .hungry: return 0.15    // almost empty
        case .medium: return 0.55    // half full
        case .full:   return 1.0     // completely full
        }
    }
}


// ══════════════════════════════════════════════════════════════
// MARK: – PetReaction
// ══════════════════════════════════════════════════════════════
// When you tap "Pet", a cute floating reaction appears.
// This enum defines all the possible reactions.
// Each time you pet, a RANDOM one is chosen — keeps it fun!

enum PetReaction: CaseIterable {
    case hearts        // 💕 "loves you"
    case sparkles      // ✨ "wow so happy"
    case zzz           // 😴 "content"
    case stars         // 🌟 "amazed"
    case musicNotes    // 🎵 "humming with joy"
    case floatingKiss  // 😘 "sending love"

    // ── The emoji shown floating above the pet ────────────────
    var display: String {
        switch self {
        case .hearts:       return "💕"
        case .sparkles:     return "✨"
        case .zzz:          return "😴"
        case .stars:        return "🌟"
        case .musicNotes:   return "🎵"
        case .floatingKiss: return "😘"
        }
    }

    // ── Small description shown briefly below the pet ─────────
    var caption: String {
        switch self {
        case .hearts:       return "Loves you!"
        case .sparkles:     return "So sparkly!"
        case .zzz:          return "So comfy..."
        case .stars:        return "You're a star!"
        case .musicNotes:   return "La la la~"
        case .floatingKiss: return "Mwah!"
        }
    }

    // ── Pick a random reaction ────────────────────────────────
    // `CaseIterable` gives us `.allCases` (the full list).
    // `.randomElement()` picks one at random.
    // `!` force-unwraps because the list is never empty.
    static func random() -> PetReaction {
        return PetReaction.allCases.randomElement()!
    }
}
