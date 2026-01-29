//
//  NetworkConfig.swift
//  ScratchTracker
//
//  Network configuration for backend API
//  Handles simulator vs device, debug vs release environments
//

import Foundation

struct NetworkConfig {
    /// Base URL for the backend API
    static var baseURL: String {
        #if DEBUG
        // Development/Testing
        return debugBaseURL
        #else
        // Production
        return productionBaseURL
        #endif
    }
    
    /// Debug/Development base URL
    private static var debugBaseURL: String {
        #if targetEnvironment(simulator)
        // iOS Simulator: Use explicit IPv4 to avoid IPv6 (::1) connection issues
        // Backend should bind to 0.0.0.0 to support both IPv4 and IPv6
        return "http://127.0.0.1:8000/api/v1"
        #else
        // Physical device: Use Mac's local network IP
        // Override with BACKEND_URL environment variable if set
        if let envURL = ProcessInfo.processInfo.environment["BACKEND_URL"] {
            return envURL
        }
        // Default to your Mac's IP (update this to match your network)
        return "http://192.168.100.145:8000/api/v1"
        #endif
    }
    
    /// Production base URL
    private static var productionBaseURL: String {
        // Production backend URL
        // Can be overridden with BACKEND_URL environment variable
        if let envURL = ProcessInfo.processInfo.environment["BACKEND_URL"] {
            return envURL
        }
        return "https://api.scratchtracker.com/api/v1"  // Example production URL
    }
    
    /// Check if backend is available (for testing)
    static func isBackendAvailable() async -> Bool {
        guard let url = URL(string: baseURL.replacingOccurrences(of: "/api/v1", with: "/health")) else {
            return false
        }
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 2
        request.httpMethod = "GET"
        
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse {
                return httpResponse.statusCode == 200
            }
        } catch {
            return false
        }
        return false
    }
}




