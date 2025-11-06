//
//  AuthenticationViewModel.swift
//  FocusTrack
//
//  Created by Yago Alonso on 6/11/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class AuthenticationViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // MARK: - Authentication Actions
    
    func signIn() {
        isLoading = true
        errorMessage = nil
        
        // TODO: Implementar lógica de inicio de sesión
        print("🔐 Iniciando sesión...")
        
        // Simulación de proceso asíncrono
        Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            isLoading = false
            print("✅ Sesión iniciada exitosamente")
        }
    }
    
    func signUp() {
        isLoading = true
        errorMessage = nil
        
        // TODO: Implementar lógica de registro
        print("📝 Registrando usuario...")
        
        // Simulación de proceso asíncrono
        Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            isLoading = false
            print("✅ Usuario registrado exitosamente")
        }
    }
}

