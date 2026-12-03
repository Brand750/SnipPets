# SnipPets 🐾

A cozy pixel-art virtual pet app for iPhone, built with SwiftUI.

Pick a pet (duck, cat, dog, hamster or bunny), keep it fed, give it pets, and save a photo of your real-life pet as a memory.

## Features

- **Five animated pets** drawn from pixel-art sprite sheets, with crisp nearest-neighbor scaling
- **Hunger system**: a Hungry → Snacky → Full state machine with a hunger bar and a Feed button that adapts to the pet's state
- **Petting reactions**: random reactions and greeting captions, each with its own sound effect
- **Style tab**: swap your pet and choose an aura color
- **Memories tab**: pick a photo of your own pet with `PhotosPicker`; the photo is stored only on your device
- Custom **Fredoka** font and sound effects played with AVFoundation

## Tech stack

- Swift and SwiftUI
- Combine timers for sprite animation
- AVFoundation for audio
- PhotosUI for picking the memory photo
- Shared app state passed through `@EnvironmentObject`

## Project structure

```
Branddd/
├── BrandddApp.swift          # App entry point
├── ContentView.swift         # Tab navigation
├── HomeView.swift            # Pet stage, hunger bar, Feed / Pet actions
├── StyleView.swift           # Pet picker and aura color
├── MemoriesView.swift        # Photo memory (stored locally)
├── PetModels.swift           # PetType, SpriteConfig, PixelPetView, AppState
├── PetStatus.swift           # HungerLevel state machine and reactions
├── SoundManager.swift        # Sound effect playback
├── ReusableComponents.swift  # Shared UI components
├── Assets.xcassets           # Sprite sheets and app icon
├── Sounds/                   # Sound effects
└── Fonts/                    # Fredoka
```

## Running it

Requirements: Xcode 26+ and iOS 26+.

1. Open `Branddd.xcodeproj`.
2. Choose your development team under *Signing & Capabilities*.
3. Run it on the simulator or on an iPhone.

## Credits

- Pixel-art sprites come from free asset packs, including the cat, dog and MrCookies packs and work by megamicrobats.
- Sound effects come from [Freesound](https://freesound.org) contributors andreangelo, bastianhallo and higgs01.
- [Fredoka](https://fonts.google.com/specimen/Fredoka) font, licensed under the SIL Open Font License.

Created by Brandon Nathan Haliman.
