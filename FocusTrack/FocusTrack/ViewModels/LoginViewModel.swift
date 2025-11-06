//
//  LoginViewModel.swift
//  FocusTrack
//
//  Created by Yago Alonso on 6/11/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class LoginViewModel: ObservableObject {
    @Published var email: String = "" {
        didSet { clearErrorIfNeeded() }
    }
    @Published var password: String = "" {
        didSet { clearErrorIfNeeded() }
    }
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var loginSuccess: Bool = false
    
    private let authService = AuthService.shared
    
    // MARK: - Helper Methods
    
    private func clearErrorIfNeeded() {
        if errorMessage != nil {
            errorMessage = nil
        }
    }
    
    // Computed property para validar el formulario
    var isFormValid: Bool {
        isValidEmail(email) && !password.isEmpty
    }
    
    // MARK: - Validation
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func validateForm() -> Bool {
        errorMessage = nil
        
        guard isValidEmail(email) else {
            errorMessage = "Por favor, ingresa un correo electrónico válido"
            return false
        }
        
        guard !password.isEmpty else {
            errorMessage = "Por favor, ingresa tu contraseña"
            return false
        }
        
        return true
    }
    
    // MARK: - Login
    
    func login() async {
        guard validateForm() else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            guard let url = APIConfig.Endpoints.login.url else {
                throw URLError(.badURL)
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            
            // Configurar headers
            for (key, value) in APIConfig.headers() {
                request.setValue(value, forHTTPHeaderField: key)
            }
            
            // Crear el body del request
            let body: [String: Any] = [
                "email": email,
                "password": password
            ]
            
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            // Realizar la petición
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw URLError(.badServerResponse)
            }
            
            // Log para debugging
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📦 Respuesta del servidor (\(httpResponse.statusCode)): \(jsonString)")
            }
            
            // Parsear la respuesta
            let decoder = JSONDecoder()
            
            if httpResponse.statusCode == 200 {
                // Login exitoso
                let loginResponse = try decoder.decode(LoginResponse.self, from: data)
                
                if loginResponse.success {
                    // Guardar token y datos del usuario usando AuthService
                    authService.saveToken(loginResponse.data.accessToken)
                    authService.saveUser(
                        id: loginResponse.data.user.id,
                        nombre: loginResponse.data.user.nombre,
                        apellido: loginResponse.data.user.apellido,
                        email: loginResponse.data.user.email
                    )
                    
                    print("✅ Login exitoso")
                    print("👤 Usuario: \(loginResponse.data.user.nombre) \(loginResponse.data.user.apellido)")
                    print("🔑 Token guardado y sesión iniciada")
                    
                    // Marcar como éxito para que la navegación se actualice
                    loginSuccess = true
                } else {
                    errorMessage = loginResponse.message ?? "Error al iniciar sesión"
                }
            } else {
                // Manejar diferentes tipos de errores
                handleErrorResponse(data: data, statusCode: httpResponse.statusCode)
            }
            
        } catch let decodingError as DecodingError {
            print("❌ Error de decodificación: \(decodingError)")
            errorMessage = "Error al procesar la respuesta del servidor"
        } catch let urlError as URLError {
            print("❌ Error de red: \(urlError.localizedDescription)")
            errorMessage = "Error de conexión. Verifica tu conexión a internet"
        } catch {
            print("❌ Error inesperado: \(error.localizedDescription)")
            errorMessage = "Error inesperado: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    // MARK: - Error Handling
    
    private func handleErrorResponse(data: Data, statusCode: Int) {
        let decoder = JSONDecoder()
        
        do {
            let errorResponse = try decoder.decode(LoginErrorResponse.self, from: data)
            
            // Construir mensaje de error basado en la respuesta
            var finalMessage = errorResponse.message ?? "Error desconocido"
            
            // Agregar información adicional del error si existe
            if let error = errorResponse.error, !error.isEmpty {
                finalMessage = error
            }
            
            // Mensajes personalizados según el código de error
            if let errorCode = errorResponse.errorCode {
                print("🔴 Error Code: \(errorCode)")
                
                switch errorCode {
                case "INVALID_CREDENTIALS":
                    finalMessage = "Credenciales incorrectas.\nVerifica tu email y contraseña."
                case "USER_NOT_FOUND":
                    finalMessage = "No existe una cuenta con este correo electrónico."
                case "ACCOUNT_DISABLED":
                    finalMessage = "Tu cuenta está deshabilitada.\nContacta con soporte."
                default:
                    break
                }
            }
            
            print("❌ Error del servidor (\(statusCode)): \(finalMessage)")
            errorMessage = finalMessage
            
        } catch {
            // Si no se puede parsear el error, mostrar mensaje genérico
            print("❌ Error al parsear respuesta de error: \(error)")
            
            switch statusCode {
            case 400:
                errorMessage = "Datos inválidos. Por favor, verifica la información."
            case 401:
                errorMessage = "Credenciales incorrectas.\nVerifica tu email y contraseña."
            case 404:
                errorMessage = "Servicio no encontrado. Verifica la URL de la API."
            case 422:
                errorMessage = "Error de validación. Verifica que todos los campos sean correctos."
            case 500:
                errorMessage = "Error del servidor. Por favor, intenta más tarde."
            default:
                errorMessage = "Error inesperado (código \(statusCode))"
            }
        }
    }
}

// MARK: - Response Models

struct LoginResponse: Codable {
    let success: Bool
    let message: String?
    let data: LoginData
}

struct LoginData: Codable {
    let user: LoginUserData
    let accessToken: String
    let tokenType: String
    
    enum CodingKeys: String, CodingKey {
        case user
        case accessToken = "access_token"
        case tokenType = "token_type"
    }
}

struct LoginUserData: Codable {
    let id: Int
    let nombre: String
    let apellido: String
    let email: String
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id, nombre, apellido, email
        case createdAt = "created_at"
    }
}

struct LoginErrorResponse: Codable {
    let success: Bool
    let message: String?
    let error: String?
    let errorCode: String?
    
    enum CodingKeys: String, CodingKey {
        case success
        case message
        case error
        case errorCode = "error_code"
    }
}

