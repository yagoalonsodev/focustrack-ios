//
//  HomeView.swift
//  FocusTrack
//
//  Created by Yago Alonso on 6/11/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authService: AuthService
    @State private var isLoggingOut = false
    @State private var showLogoutError = false
    @State private var errorMessage = ""
    @State private var isAnimating = false
    @State private var isPulsing = false
    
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
            
            VStack(spacing: 32) {
                Spacer()
                
                // Icono de bienvenida
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80, weight: .thin))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.green, .blue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .scaleEffect((isAnimating ? 1.0 : 0.5) * (isPulsing ? 1.05 : 1.0))
                        .opacity(isAnimating ? 1.0 : 0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1), value: isAnimating)
                        .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isPulsing)
                    
                    Text("¡Bienvenido!")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                        .offset(y: isAnimating ? 0 : 20)
                        .opacity(isAnimating ? 1.0 : 0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2), value: isAnimating)
                    
                    if let user = authService.currentUser {
                        VStack(spacing: 8) {
                            Text(user.fullName)
                                .font(.system(size: 24, weight: .semibold, design: .rounded))
                                .foregroundColor(.primary)
                            
                            Text(user.email)
                                .font(.system(size: 16, weight: .regular, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 8)
                        .offset(y: isAnimating ? 0 : 20)
                        .opacity(isAnimating ? 1.0 : 0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3), value: isAnimating)
                    }
                    
                    Text("Has iniciado sesión correctamente en FocusTrack")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                        .padding(.top, 8)
                        .offset(y: isAnimating ? 0 : 20)
                        .opacity(isAnimating ? 1.0 : 0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.4), value: isAnimating)
                }
                
                Spacer()
                
                // Información de sesión
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "lock.shield.fill")
                            .foregroundColor(.green)
                        Text("Sesión activa y segura")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.green.opacity(0.1))
                    )
                }
                .padding(.horizontal, 32)
                .scaleEffect(isAnimating ? 1.0 : 0.9)
                .opacity(isAnimating ? 1.0 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.5), value: isAnimating)
                
                // Botón de Cerrar Sesión
                Button(action: {
                    Task {
                        await handleLogout()
                    }
                }) {
                    ZStack {
                        Text("Cerrar Sesión")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .opacity(isLoggingOut ? 0 : 1)
                        
                        if isLoggingOut {
                            ProgressView()
                                .tint(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        LinearGradient(
                            colors: [.red, Color(red: 0.9, green: 0.3, blue: 0.3)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: .red.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .disabled(isLoggingOut)
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
                .offset(y: isAnimating ? 0 : 30)
                .opacity(isAnimating ? 1.0 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.6), value: isAnimating)
            }
        }
        .onAppear {
            withAnimation {
                isAnimating = true
            }
            // Iniciar el pulso después de que termine la animación de entrada
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                isPulsing = true
            }
        }
        .alert("Error al cerrar sesión", isPresented: $showLogoutError) {
            Button("Aceptar") {
                showLogoutError = false
            }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Logout Handler
    
    private func handleLogout() async {
        isLoggingOut = true
        
        do {
            try await authService.logout()
            print("✅ Logout exitoso")
        } catch {
            print("❌ Error en logout: \(error.localizedDescription)")
            errorMessage = "No se pudo cerrar sesión: \(error.localizedDescription)"
            showLogoutError = true
        }
        
        isLoggingOut = false
    }
}

#Preview {
    HomeView()
        .environmentObject(AuthService.shared)
}

