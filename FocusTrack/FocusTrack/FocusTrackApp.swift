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
            Group {
                if authService.isAuthenticated {
                    HomeView()
                        .environmentObject(authService)
                } else {
                    AuthenticationView()
                        .environmentObject(authService)
                }
            }
            .animation(.easeInOut, value: authService.isAuthenticated)
        }
        .modelContainer(sharedModelContainer)
    }
}
