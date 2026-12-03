//
//  ReusableComponents.swift
//  Branddd
//
//  Created by Brandon Nathan Haliman on 27/03/26.
//
// ─────────────────────────────────────────────────────────────
// All small, reusable building‑block views live here.
// Think of each one as a LEGO brick — defined once, used many
// times across different screens.
// ─────────────────────────────────────────────────────────────

import SwiftUI


// ═══════════════════════════════════════════════════════════════
// MARK: – AuraView
// ═══════════════════════════════════════════════════════════════
// Draws a soft glowing circle behind the pet image.
// It takes a `color` parameter so the same view works for all
// 5 aura colours — you just pass in a different value.

struct AuraView: View {
    // `let` means this value is given to us from outside (the
    // parent view) and won't change while this view is alive.
    let color: Color

    var body: some View {
        Circle()
            .fill(color)                      // fill with the chosen aura colour
            .frame(width: 220, height: 220)   // slightly larger than the pet
            .blur(radius: 40)                 // soft glow  blur effect
            .animation(.easeInOut(duration: 0.5), value: color)
            // ↑ Whenever `color` changes, smoothly transition
            //   instead of jumping instantly.
    }
}


// ══════════════════════════════════════════════════════════════
// MARK: – ExcitementEffectView (UPDATED — accepts custom emoji)
// ══════════════════════════════════════════════════════════════
// This REPLACES the ExcitementEffectView in ReusableComponents.swift
//
// The only change: it now accepts an `emoji: String` parameter
// instead of always showing 💖. Everything else is identical.
//
// HOW TO UPDATE ReusableComponents.swift:
// 1. Find ExcitementEffectView in ReusableComponents.swift
// 2. Replace the entire struct with this one below.
 
struct ExcitementEffectView: View {
    @Binding var isShowing: Bool
 
    // NEW: customizable emoji — defaults to 💖 so old code still works
    var emoji: String = "💖"
 
    // Local animation state — only this view needs these
    @State private var opacity: Double  = 0
    @State private var yOffset: CGFloat = 0
    @State private var scale:  CGFloat  = 0.5
 
    var body: some View {
        if isShowing {
            // Use `emoji` variable instead of hardcoded "💖"
            Text(emoji)
                .font(.system(size: 44))
                .scaleEffect(scale)
                .offset(y: yOffset)
                .opacity(opacity)
                .onAppear {
                    // Animate IN — spring bounce
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                        scale   = 1.2
                        opacity = 1.0
                        yOffset = -20
                    }
 
                    // Animate OUT after 0.8 seconds
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        withAnimation(.easeOut(duration: 0.4)) {
                            opacity = 0
                            yOffset = -60
                            scale   = 0.8
                        }
                        // Tell the parent the effect is done
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                            isShowing = false
                        }
                    }
                }
        }
    }
}
 


// ═══════════════════════════════════════════════════════════════
// MARK: – PetSelectorButton
// ═══════════════════════════════════════════════════════════════
// One tappable pet card. StyleView creates 5 of these in a loop,
// passing a different `petType` each time.

struct PetSelectorButton: View {
    @EnvironmentObject var appState: AppState
    let petType:     PetType
    let isSelected:  Bool         // is THIS pet the active one?
    let onTap:       () -> Void   // closure called when tapped

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                // Try to show the pet image; fall back to emoji.
                PixelPetView(
                    config: petType.spriteConfig,
                      displaySize: 52
                  )
                    .scaledToFit()
                    .frame(width: 52, height: 52)

                Text(petType.displayName)
                    .font(.caption)
                    .fontWeight(isSelected ? .bold : .regular)
                    .foregroundColor(isSelected ? .primary : .secondary)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected
                          ? Color.accentColor.opacity(0.18)
                          : Color(.systemGray6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.accentColor : .clear, lineWidth: 2)
            )
            // Gently pop when selected.
            .scaleEffect(isSelected ? 1.06 : 1.0)
            .animation(.spring(response: 0.3), value: isSelected)
        }
        .buttonStyle(.plain)   // removes the default blue highlight
    }
}


// ═══════════════════════════════════════════════════════════════
// MARK: – ColorSwatchButton
// ═══════════════════════════════════════════════════════════════
// One colour circle in the aura colour picker row.

struct ColorSwatchButton: View {
    let auraColor:  AuraColor
    let isSelected: Bool
    let onTap:      () -> Void

    var body: some View {
        Button(action: onTap) {
            Circle()
                .fill(auraColor.swatchColor)
                .frame(width: 40, height: 40)
                .overlay(
                    // White ring on top when selected.
                    Circle()
                        .stroke(Color.white, lineWidth: isSelected ? 3 : 0)
                )
                .overlay(
                    // Outer coloured ring to make selection obvious.
                    Circle()
                        .stroke(auraColor.swatchColor, lineWidth: isSelected ? 2 : 0)
                        .padding(-4)
                )
                .shadow(color: auraColor.swatchColor.opacity(0.5),
                        radius: isSelected ? 8 : 0)
                .scaleEffect(isSelected ? 1.15 : 1.0)
                .animation(.spring(response: 0.3), value: isSelected)
        }
        .buttonStyle(.plain)
    }
}


// ═══════════════════════════════════════════════════════════════
// MARK: – ActionButton  (Feed / Pet)
// ═══════════════════════════════════════════════════════════════
// Shared style for the Feed and Pet buttons on HomeView.

struct ActionButton: View {
    let label:  String   // e.g. "Feed 🍖"
    let onTap:  () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(label)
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
