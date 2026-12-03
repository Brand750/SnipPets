//
//  SoundManager.swift
//  SnipPets
//
//  Created by Brandon Nathan Haliman on 01/04/26.
//
//  ─────────────────────────────────────────────────────────────
//  STEP 1 OF 4 — Sound Effects
//
//  What this file does:
//  This is your "DJ booth" for the app. It holds one simple
//  function: play a sound by name. Every other view just calls
//  SoundManager.shared.play("nom") and forgets about it.
//
//  HOW SOUNDS WORK IN iOS:
//  We use AVFoundation — Apple's audio/video framework.
//  AVAudioPlayer loads a sound file from your app bundle and
//  plays it. That's it!
//
//  HOW TO ADD YOUR OWN SOUND FILES:
//  1. Find a free .mp3 or .wav file (or record one yourself)
//  2. Drag it into your Xcode project (tick "Copy if needed")
//  3. Make sure your app target is checked in the dialog
//  4. Call SoundManager.shared.play("yourFileName") anywhere
//  ─────────────────────────────────────────────────────────────

import AVFoundation   // Apple's audio framework

// `final class` means no other class can inherit from this one.
// That's fine — we only ever need one SoundManager.
final class SoundManager {

    // ── Singleton ─────────────────────────────────────────────
    // A "singleton" is an object that only exists ONCE in the app.
    // Instead of creating `let s = SoundManager()` every time,
    // you just write `SoundManager.shared` from anywhere.
    // `static` means it belongs to the TYPE, not an instance.
    static let shared = SoundManager()

    // `private init` prevents anyone from writing SoundManager()
    // outside this file — they MUST use SoundManager.shared.
    private init() {}

    // ── Player ────────────────────────────────────────────────
    // We keep ONE player alive at a time.
    // If you play a second sound before the first finishes,
    // the first one stops — like a single speaker.
    private var player: AVAudioPlayer?

    // ── play(_:) ──────────────────────────────────────────────
    // Call this with the filename (no extension needed if you
    // pass the extension separately as `withExtension`).
    //
    // Example: SoundManager.shared.play("nom")
    //   → looks for "nom.mp3" in your app bundle
    //
    // If the file isn't found, we just skip silently —
    // the app won't crash. Great while you're still adding sounds!
    func play(_ name: String, withExtension ext: String = "wav") {

        // `Bundle.main` is your app's built-in file storage.
        // `url(forResource:withExtension:)` finds the file path.
        // The `guard` bails out early if the file doesn't exist.
        guard let url = Bundle.main.url(
            forResource: name,
            withExtension: ext
        ) else {
            // Sound file not found — just print a note and return.
            // This is safe: the app keeps working, just silently.
            print("⚠️ SoundManager: '\(name).\(ext)' not found in bundle.")
            return
        }

        do {
            // `try` because file reading can fail (e.g. corrupt file).
            // `catch` handles any errors gracefully.
            player = try AVAudioPlayer(contentsOf: url)

            // `prepareToPlay()` pre-loads the audio buffer so
            // playback starts instantly without a tiny delay.
            player?.prepareToPlay()
            player?.play()

        } catch {
            // Something went wrong loading the audio.
            // Print the error so you can debug it, but don't crash.
            print("⚠️ SoundManager: Failed to play '\(name)'. Error: \(error)")
        }
    }

    // ── Convenience Methods ───────────────────────────────────
    // These named methods wrap `play()` so the rest of the app
    // never needs to remember filenames — just call a clear name.
    //
    // 🔊 SOUND FILES TO ADD TO YOUR XCODE PROJECT:
    //   feed_sound.mp3   → a cute "nom nom" or chewing sound
    //   pet_sound.mp3    → a happy squeak or purr
    //   full_sound.mp3   → a satisfied "boing" or burp
    //
    //   Free sources: freesound.org, pixabay.com/music, zapsplat.com

    func playFeedSound() {
        play("feed_sound")    // plays feed_sound.mp3
    }

    func playPetSound() {
        play("pet_sound")     // plays pet_sound.mp3
    }

    func playFullSound() {
        play("full_sound")    // plays full_sound.mp3 (when pet is full)
    }
}
