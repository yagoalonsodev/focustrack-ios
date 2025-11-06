//
//  FocusTrackApp.swift
//  FocusTrack
//
//  Created by Yago Alonso on 5/11/25.
//

import SwiftUI
import SwiftData

@main
struct FocusTrackApp: App {
    @StateObject private var authService = AuthService.shared
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ZStack {
                if authService.isAuthenticated {
                    HomeView()
                        .environmentObject(authService)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.95)).combined(with: .move(edge: .trailing)),
                            removal: .opacity.combined(with: .scale(scale: 1.05)).combined(with: .move(edge: .leading))
                        ))
                        .zIndex(1)
                } else {
                    AuthenticationView()
                        .environmentObject(authService)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.95)).combined(with: .move(edge: .leading)),
                            removal: .opacity.combined(with: .scale(scale: 1.05)).combined(with: .move(edge: .trailing))
                        ))
                        .zIndex(0)
                }
            }
            .animation(.spring(response: 0.6, dampingFraction: 0.8, blendDuration: 0), value: authService.isAuthenticated)
        }
        .modelContainer(sharedModelContainer)
    }
}
