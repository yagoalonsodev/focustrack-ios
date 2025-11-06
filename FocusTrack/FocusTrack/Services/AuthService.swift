//
//  AuthService.swift
//  FocusTrack
//
//  Created by Yago Alonso on 6/11/25.
//

import Foundation
import Combine

@MainActor
class AuthService: ObservableObject {
    static let shared = AuthService()
    
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User?
    
    private init() {
        checkAuthenticationStatus()
    }
    
    // MARK: - Authentication Status
    
    func checkAuthenticationStatus() {
        if let token = getToken(), !token.isEmpty {
            isAuthenticated = true
            loadCurrentUser()
        } else {
            isAuthenticated = false
            currentUser = nil
        }
    }
    
    // MARK: - Token Management
    
    func saveToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: "auth_token")
        isAuthenticated = true
    }
    
    func getToken() -> String? {
        return UserDefaults.standard.string(forKey: "auth_token")
    }
    
    // MARK: - User Management
    
    func saveUser(id: Int, nombre: String, apellido: String, email: String) {
        UserDefaults.standard.set(id, forKey: "user_id")
        UserDefaults.standard.set(nombre, forKey: "user_nombre")
        UserDefaults.standard.set(apellido, forKey: "user_apellido")
        UserDefaults.standard.set(email, forKey: "user_email")
        
        currentUser = User(
            id: id,
            nombre: nombre,
            apellido: apellido,
            email: email
        )
    }
    
    private func loadCurrentUser() {
        guard let id = UserDefaults.standard.value(forKey: "user_id") as? Int,
              let nombre = UserDefaults.standard.string(forKey: "user_nombre"),
              let apellido = UserDefaults.standard.string(forKey: "user_apellido"),
              let email = UserDefaults.standard.string(forKey: "user_email") else {
            return
        }
        
        currentUser = User(
            id: id,
            nombre: nombre,
            apellido: apellido,
            email: email
        )
    }
    
    // MARK: - Logout
    
    func logout() async throws {
        guard let token = getToken() else {
            clearSession()
            return
        }
        
        // Llamar al endpoint de logout
        guard let url = APIConfig.Endpoints.logout.url else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        // Agregar headers con token
        for (key, value) in APIConfig.headers(withToken: token) {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                print("📤 Logout response: \(httpResponse.statusCode)")
                
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("📦 Respuesta: \(jsonString)")
                }
            }
            
            // Limpiar la sesión local independientemente de la respuesta
            clearSession()
            
        } catch {
            print("⚠️ Error en logout del servidor, limpiando sesión local: \(error.localizedDescription)")
            // Aunque falle la llamada al servidor, limpiamos la sesión local
            clearSession()
        }
    }
    
    private func clearSession() {
        // Limpiar todos los datos de sesión
        UserDefaults.standard.removeObject(forKey: "auth_token")
        UserDefaults.standard.removeObject(forKey: "user_id")
        UserDefaults.standard.removeObject(forKey: "user_nombre")
        UserDefaults.standard.removeObject(forKey: "user_apellido")
        UserDefaults.standard.removeObject(forKey: "user_email")
        
        isAuthenticated = false
        currentUser = nil
        
        print("🚪 Sesión cerrada correctamente")
    }
}

// MARK: - User Model

struct User: Codable {
    let id: Int
    let nombre: String
    let apellido: String
    let email: String
    
    var fullName: String {
        return "\(nombre) \(apellido)"
    }
}

