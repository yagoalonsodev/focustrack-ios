//
//  AuthenticationView.swift
//  FocusTrack
//
//  Created by Yago Alonso on 6/11/25.
//

import SwiftUI

struct AuthenticationView: View {
    @StateObject private var viewModel = AuthenticationViewModel()
    @State private var showRegisterView = false
    
    var body: some View {
        ZStack {
            // Fondo degradado suave al estilo Apple
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.95, green: 0.97, blue: 1.0),
                    Color(red: 0.98, green: 0.98, blue: 1.0)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                // Logo o título de la app
                VStack(spacing: 12) {
                    Image(systemName: "target")
                        .font(.system(size: 70, weight: .thin))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text("FocusTrack")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text("Mantén tu enfoque, alcanza tus metas")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .padding(.bottom, 60)
                
                Spacer()
                
                // Botones de autenticación
                VStack(spacing: 16) {
                    // Botón de Iniciar Sesión (primario)
                    Button(action: {
                        viewModel.signIn()
                    }) {
                        ZStack {
                            Text("Iniciar Sesión")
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
                                colors: [.blue, Color(red: 0.4, green: 0.5, blue: 1.0)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                    .disabled(viewModel.isLoading)
                    
                    // Botón de Registrarse (secundario)
                    Button(action: {
                        showRegisterView = true
                    }) {
                        ZStack {
                            Text("Registrarse")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(.blue)
                                .opacity(viewModel.isLoading ? 0 : 1)
                            
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.blue)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 5)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.blue.opacity(0.3), lineWidth: 1.5)
                        )
                    }
                    .disabled(viewModel.isLoading)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
                
                // Texto de privacidad (opcional)
                Text("Al continuar, aceptas nuestros Términos y Condiciones")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showRegisterView) {
            RegisterView()
        }
    }
}

#Preview {
    AuthenticationView()
}

