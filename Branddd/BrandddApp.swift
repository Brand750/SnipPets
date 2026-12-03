//
//  BrandddApp.swift
//  Branddd
//
//  Created by Brandon Nathan Haliman on 26/03/26.
//

import SwiftUI
    
@main
struct BrandddApp: App {
    @StateObject private var appState = AppState()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
        .preferredColorScheme(.dark)
}
