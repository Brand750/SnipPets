//
//  MemoriesView.swift
//  Branddd
//
//  Created by Brandon Nathan Haliman on 27/03/26.
//
// MemoriesView.swift
// ─────────────────────────────────────────────────────────────
// Page 3 — upload one photo and keep it as a local memory.
//
// Frameworks used here:
//   • PhotosUI   → PhotosPicker (system photo library picker)
//   • SwiftUI    → everything else
// ─────────────────────────────────────────────────────────────

import SwiftUI
import PhotosUI   // needed for PhotosPicker and PhotosPickerItem


struct MemoriesView: View {

    // ── State ─────────────────────────────────────────────────
    // `@State` owns a value inside this view. When it changes,
    // SwiftUI automatically redraws the view. Use @State for
    // values that only THIS view cares about.

    // The item selected from the photo picker (just a reference,
    // not the actual image data yet).
    @State private var selectedItem: PhotosPickerItem? = nil

    // The loaded image to display — nil until the user picks one.
    @State private var displayImage: Image? = nil

    // Track whether we're loading the image from the picker.
    @State private var isLoading: Bool = false

    // Controls whether the delete‑confirmation alert is shown.
    @State private var showDeleteAlert: Bool = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {

                    // ── Photo Display Area ─────────────────────
                    PhotoDisplayArea(
                        image:           displayImage,
                        isLoading:       isLoading,
                        onDeleteTapped:  { showDeleteAlert = true }
                    )

                    // ── Picker Button ─────────────────────────
                    // `PhotosPicker` is a SwiftUI view that shows
                    // the system photo library. When the user
                    // picks something, it writes to `selectedItem`.
                    PhotosPicker(
                        selection:  $selectedItem,
                        matching:   .images              // images only
                    ) {
                        Label("Choose a Memory Photo",
                              systemImage: "photo.on.rectangle.angled")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(Color.accentColor)
                                    .shadow(color: Color.accentColor.opacity(0.35),
                                            radius: 8, y: 4)
                            )
                    }
                    // When `selectedItem` changes (user picked a photo),
                    // load the actual image data.
                    .onChange(of: selectedItem) { _, newItem in
                        guard let newItem else { return }
                        loadPhoto(from: newItem)
                    }

                    // Hint text beneath the button.
                    Text("Your photo is saved locally\nand stays private on your device.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            }
            .navigationTitle("Memories 📸")
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            // ── Delete Confirmation Alert ───────────────────
            // `alert` modifier shows an iOS system alert dialog.
            .alert("Delete Memory?", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) {
                    deletePhoto()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This will remove your saved memory photo.")
            }
        }
        // Reload the saved photo every time this tab appears.
        .onAppear {
            loadSavedPhoto()
        }
    }


    // ── Helpers ───────────────────────────────────────────────

    // Load the picked photo's data from the PhotosPicker item,
    // save it to disk, then display it.
    private func loadPhoto(from item: PhotosPickerItem) {
        isLoading = true

        // `loadTransferable` asynchronously fetches the raw data.
        // `Task { }` creates a lightweight async context (Swift
        //  Concurrency). We need this because loading can take time.
        Task {
            do {
                if let data = try await item.loadTransferable(type: Data.self) {
                    // Save to disk so it survives app restarts.
                    PhotoPersistence.save(data)

                    // Convert Data → UIImage → Image for SwiftUI.
                    if let uiImage = UIImage(data: data) {
                        // `await MainActor.run` brings us back to the
                        // main thread before touching @State (required).
                        await MainActor.run {
                            displayImage = Image(uiImage: uiImage)
                            isLoading    = false
                        }
                    }
                }
            } catch {
                // If loading failed, just stop the spinner.
                await MainActor.run { isLoading = false }
                print("Photo load error: \(error)")
            }
        }
    }

    // Try to load a previously saved photo from disk.
    private func loadSavedPhoto() {
        if let data = PhotoPersistence.load(),
           let uiImage = UIImage(data: data) {
            displayImage = Image(uiImage: uiImage)
        }
    }

    // Remove the saved photo from disk and clear the display.
    private func deletePhoto() {
        PhotoPersistence.delete()
        displayImage = nil
        selectedItem = nil
    }
}


// ─────────────────────────────────────────────────────────────
// MARK: – PhotoDisplayArea
// ─────────────────────────────────────────────────────────────

private struct PhotoDisplayArea: View {
    let image:          Image?       // nil → show placeholder
    let isLoading:      Bool
    let onDeleteTapped: () -> Void

    var body: some View {
        ZStack {
            if isLoading {
                // Loading spinner while the photo data transfers.
                ProgressView("Loading…")
                    .frame(height: 280)

            } else if let image {
                // ── Saved Photo ────────────────────────────────
                image
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 280)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .shadow(color: .black.opacity(0.15), radius: 12, y: 6)
                    .overlay(alignment: .topTrailing) {
                        // Delete button floats on the top‑right corner.
                        Button(action: onDeleteTapped) {
                            Image(systemName: "trash.circle.fill")
                                .font(.title)
                                .foregroundStyle(.white, Color.red)
                                .shadow(radius: 4)
                        }
                        .padding(12)
                    }

            } else {
                // ── Placeholder when no photo saved ───────────
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemGray5))
                    .frame(maxWidth: .infinity)
                    .frame(height: 280)
                    .overlay {
                        VStack(spacing: 12) {
                            Image(systemName: "photo.fill")
                                .font(.system(size: 52))
                                .foregroundColor(.secondary)
                            Text("No memory yet")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("Upload a photo of your real pet!")
                                .font(.caption)
                                .foregroundColor(.secondary.opacity(0.7))
                        }
                    }
            }
        }
        // Smooth crossfade when switching between states.
        .animation(.easeInOut(duration: 0.3), value: isLoading)
    }
}


// ─────────────────────────────────────────────────────────────
// MARK: – PhotoPersistence  (local file storage helper)
// ─────────────────────────────────────────────────────────────
// This is a simple namespace (enum with no cases = can't be
// instantiated — just a container for static functions).
//
// We save the JPEG data to a fixed path inside the app's private
// Documents directory. This folder is backed up by iCloud and
// persists across app updates.

enum PhotoPersistence {

    // The file URL where we save the memory photo.
    private static var fileURL: URL {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("memory_photo.jpg")
    }

    static func save(_ data: Data) {
        // `try?` means "try this, but if it fails just return nil"
        // — we silence the error for simplicity.
        try? data.write(to: fileURL)
    }

    static func load() -> Data? {
        try? Data(contentsOf: fileURL)
    }

    static func delete() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}


#Preview {
    MemoriesView()
}
