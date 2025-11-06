//
//  RegisterView.swift
//  FocusTrack
//
//  Created by Yago Alonso on 6/11/25.
//

import SwiftUI

struct RegisterView: View {
    @StateObject private var viewModel = RegisterViewModel()
    @Environment(\.dismiss) private var dismiss
    @Binding var activeSheet: AuthSheet?
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            // Fondo degradado
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.95, green: 0.97, blue: 1.0),
                    Color(red: 0.98, green: 0.98, blue: 1.0)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 60, weight: .thin))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .padding(.top, 60)
                            .scaleEffect(isAnimating ? 1.0 : 0.5)
                            .opacity(isAnimating ? 1.0 : 0)
                        
                        Text("Crear Cuenta")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                            .offset(y: isAnimating ? 0 : 20)
                            .opacity(isAnimating ? 1.0 : 0)
                        
                        Text("Completa tus datos para comenzar")
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundColor(.secondary)
                            .offset(y: isAnimating ? 0 : 20)
                            .opacity(isAnimating ? 1.0 : 0)
                    }
                    .padding(.bottom, 20)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isAnimating)
                    
                    // Formulario
                    VStack(spacing: 20) {
                        // Campo Nombre
                        CustomTextField(
                            icon: "person",
                            placeholder: "Nombre",
                            text: $viewModel.nombre,
                            keyboardType: .default
                        )
                        
                        // Campo Apellido
                        CustomTextField(
                            icon: "person.fill",
                            placeholder: "Apellido",
                            text: $viewModel.apellido,
                            keyboardType: .default
                        )
                        
                        // Campo Email
                        CustomTextField(
                            icon: "envelope",
                            placeholder: "Correo electrónico",
                            text: $viewModel.email,
                            keyboardType: .emailAddress
                        )
                        .textInputAutocapitalization(.never)
                        
                        // Campo Contraseña
                        CustomSecureField(
                            icon: "lock",
                            placeholder: "Contraseña",
                            text: $viewModel.password
                        )
                        
                        // Campo Confirmar Contraseña
                        CustomSecureField(
                            icon: "lock.fill",
                            placeholder: "Confirmar contraseña",
                            text: $viewModel.confirmPassword
                        )
                    }
                    .padding(.horizontal, 32)
                    .offset(y: isAnimating ? 0 : 30)
                    .opacity(isAnimating ? 1.0 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1), value: isAnimating)
                    
                    // Mensaje de error
                    if let errorMessage = viewModel.errorMessage {
                        VStack(spacing: 8) {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.system(size: 14))
                                Text("Error")
                                    .font(.system(size: 14, weight: .bold))
                            }
                            .foregroundColor(.red)
                            
                            Text(errorMessage)
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(.red.opacity(0.9))
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.red.opacity(0.1))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.red.opacity(0.3), lineWidth: 1)
                        )
                        .padding(.horizontal, 32)
                        .transition(.opacity.combined(with: .scale))
                        .animation(.spring(response: 0.3), value: viewModel.errorMessage)
                    }
                    
                    // Botón de Registro
                    Button(action: {
                        Task {
                            await viewModel.register()
                        }
                    }) {
                        ZStack {
                            Text("Registrarse")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                                .opacity(viewModel.isLoading ? 0 : 1)
                            
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            LinearGradient(
                                colors: viewModel.isFormValid ? 
                                    [.blue, Color(red: 0.4, green: 0.5, blue: 1.0)] :
                                    [.gray.opacity(0.5), .gray.opacity(0.6)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(
                            color: viewModel.isFormValid ? .blue.opacity(0.3) : .clear,
                            radius: 10,
                            x: 0,
                            y: 5
                        )
                    }
                    .disabled(!viewModel.isFormValid || viewModel.isLoading)
                    .padding(.horizontal, 32)
                    .padding(.top, 8)
                    .offset(y: isAnimating ? 0 : 30)
                    .opacity(isAnimating ? 1.0 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2), value: isAnimating)
                    
                    // Link para iniciar sesión
                    HStack(spacing: 4) {
                        Text("¿Ya tienes cuenta?")
                            .font(.system(size: 15, weight: .regular))
                            .foregroundColor(.secondary)
                        
                        Button(action: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                activeSheet = .login
                            }
                        }) {
                            Text("Inicia sesión")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.bottom, 40)
                    .opacity(isAnimating ? 1.0 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3), value: isAnimating)
                }
            }
        }
        .onAppear {
            withAnimation {
                isAnimating = true
            }
        }
        .onChange(of: viewModel.registrationSuccess) { success in
            if success {
                // Pequeño delay para que el usuario vea que se completó
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    activeSheet = nil
                }
            }
        }
    }
}

// MARK: - Custom TextField Component
struct CustomTextField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.blue.opacity(0.7))
                .frame(width: 24)
            
            TextField(placeholder, text: $text)
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .keyboardType(keyboardType)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.blue.opacity(0.1), lineWidth: 1)
        )
    }
}

// MARK: - Custom SecureField Component
struct CustomSecureField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    @State private var isSecure: Bool = true
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.blue.opacity(0.7))
                .frame(width: 24)
            
            if isSecure {
                SecureField(placeholder, text: $text)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .autocorrectionDisabled()
            } else {
                TextField(placeholder, text: $text)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .autocorrectionDisabled()
            }
            
            Button(action: {
                isSecure.toggle()
            }) {
                Image(systemName: isSecure ? "eye.slash" : "eye")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.blue.opacity(0.1), lineWidth: 1)
        )
    }
}

#Preview {
    RegisterView(activeSheet: .constant(.register))
}

