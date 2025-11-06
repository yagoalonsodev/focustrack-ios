//
//  RegisterViewModel.swift
//  FocusTrack
//
//  Created by Yago Alonso on 6/11/25.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class RegisterViewModel: ObservableObject {
    @Published var nombre: String = "" {
        didSet { clearErrorIfNeeded() }
    }
    @Published var apellido: String = "" {
        didSet { clearErrorIfNeeded() }
    }
    @Published var email: String = "" {
        didSet { clearErrorIfNeeded() }
    }
    @Published var password: String = "" {
        didSet { clearErrorIfNeeded() }
    }
    @Published var confirmPassword: String = "" {
        didSet { clearErrorIfNeeded() }
    }
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var registrationSuccess: Bool = false
    
    private let authService = AuthService.shared
    
    // MARK: - Helper Methods
    
    private func clearErrorIfNeeded() {
        if errorMessage != nil {
            errorMessage = nil
        }
    }
    
    // Computed property para validar el formulario
    var isFormValid: Bool {
        !nombre.isEmpty &&
        !apellido.isEmpty &&
        isValidEmail(email) &&
        password.count >= 8 &&
        password == confirmPassword
    }
    
    // MARK: - Validation Methods
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func validateForm() -> Bool {
        errorMessage = nil
        
        guard !nombre.isEmpty else {
            errorMessage = "Por favor, ingresa tu nombre"
            return false
        }
        
        guard !apellido.isEmpty else {
            errorMessage = "Por favor, ingresa tu apellido"
            return false
        }
        
        guard isValidEmail(email) else {
            errorMessage = "Por favor, ingresa un correo electrónico válido"
            return false
        }
        
        guard password.count >= 8 else {
            errorMessage = "La contraseña debe tener al menos 8 caracteres"
            return false
        }
        
        guard password == confirmPassword else {
            errorMessage = "Las contraseñas no coinciden"
            return false
        }
        
        return true
    }
    
    // MARK: - Registration
    
    func register() async {
        guard validateForm() else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            guard let url = APIConfig.Endpoints.register.url else {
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
                "nombre": nombre,
                "apellido": apellido,
                "email": email,
                "password": password,
                "password_confirmation": confirmPassword  
            ]
            
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            // Realizar la petición
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw URLError(.badServerResponse)
            }
            
            // Parsear la respuesta
            let decoder = JSONDecoder()
            
            // Log para debugging
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📦 Respuesta del servidor (\(httpResponse.statusCode)): \(jsonString)")
            }
            
            if httpResponse.statusCode == 201 {
                // Registro exitoso
                let registerResponse = try decoder.decode(RegisterResponse.self, from: data)
                
                if registerResponse.success {
                    // Guardar token y datos del usuario usando AuthService
                    authService.saveToken(registerResponse.data.accessToken)
                    authService.saveUser(
                        id: registerResponse.data.user.id,
                        nombre: registerResponse.data.user.nombre,
                        apellido: registerResponse.data.user.apellido,
                        email: registerResponse.data.user.email
                    )
                    
                    print("✅ Usuario registrado exitosamente")
                    print("👤 Usuario: \(registerResponse.data.user.nombre) \(registerResponse.data.user.apellido)")
                    print("🔑 Token guardado y sesión iniciada")
                    
                    // Marcar como éxito para que la vista se cierre automáticamente
                    registrationSuccess = true
                } else {
                    errorMessage = registerResponse.message ?? "Error al registrar el usuario"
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
            let errorResponse = try decoder.decode(ErrorResponse.self, from: data)
            
            // Construir mensaje de error basado en la respuesta
            var finalMessage = errorResponse.message ?? "Error desconocido"
            
            // Agregar información adicional del error si existe
            if let error = errorResponse.error, !error.isEmpty {
                finalMessage += "\n\nDetalles: \(error)"
            }
            
            // Mostrar código de error si existe
            if let errorCode = errorResponse.errorCode {
                print("🔴 Error Code: \(errorCode)")
                
                // Mensajes personalizados según el código de error
                switch errorCode {
                case "EMAIL_ALREADY_EXISTS":
                    finalMessage = "Este correo electrónico ya está registrado.\nPor favor, intenta con otro o inicia sesión."
                case "DATABASE_ERROR":
                    finalMessage = "Error de base de datos.\nPor favor, intenta nuevamente más tarde."
                case "REGISTRATION_ERROR":
                    finalMessage = errorResponse.message ?? "Error al registrar el usuario"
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
                errorMessage = "No autorizado. Por favor, verifica tus credenciales."
            case 404:
                errorMessage = "Servicio no encontrado. Verifica la URL de la API."
            case 409:
                errorMessage = "El correo electrónico ya está registrado."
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

struct RegisterResponse: Codable {
    let success: Bool
    let message: String?
    let data: RegisterData
}

struct RegisterData: Codable {
    let user: UserData
    let accessToken: String
    let tokenType: String
    
    enum CodingKeys: String, CodingKey {
        case user
        case accessToken = "access_token"
        case tokenType = "token_type"
    }
}

struct UserData: Codable {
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

struct ErrorResponse: Codable {
    let success: Bool
    let message: String?
    let error: String?
    let errorCode: String?
    let field: String?
    let sqlCode: String?
    let trace: String?
    
    enum CodingKeys: String, CodingKey {
        case success
        case message
        case error
        case errorCode = "error_code"
        case field
        case sqlCode = "sql_code"
        case trace
    }
}

