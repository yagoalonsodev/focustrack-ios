//
//  APIConfig.swift
//  FocusTrack
//
//  Created by Yago Alonso on 6/11/25.
//

import Foundation

enum APIConfig {
    // MARK: - Base URL
    // ⚠️ IMPORTANTE: Cambia el puerto según donde corra tu servidor Laravel
    // Por defecto Laravel usa el puerto 8000, pero puede variar
    static let baseURL = "http://127.0.0.1:8001/api"
    
    // MARK: - Endpoints
    enum Endpoints {
        case register
        case login
        case logout
        case getUser
        
        var path: String {
            switch self {
            case .register:
                return "/auth/register"
            case .login:
                return "/auth/login"
            case .logout:
                return "/auth/logout"
            case .getUser:
                return "/user"
            }
        }
        
        var url: URL? {
            return URL(string: APIConfig.baseURL + path)
        }
    }
    
    // MARK: - Headers
    static func headers(withToken token: String? = nil) -> [String: String] {
        var headers: [String: String] = [
            "Content-Type": "application/json",
            "Accept": "application/json"
        ]
        
        if let token = token {
            headers["Authorization"] = "Bearer \(token)"
        }
        
        return headers
    }
}

