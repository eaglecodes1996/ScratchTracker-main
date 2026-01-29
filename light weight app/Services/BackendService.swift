//
//  BackendService.swift
//  ScratchTracker
//
//  Service layer for backend integration
//

import Foundation
import Combine
import UIKit

class BackendService: ObservableObject {
    static let shared = BackendService()
    
    private let apiClient = APIClient.shared
    private let deviceID: String
    
    @Published var isAuthenticated = false
    @Published var lastExportDate: Date?
    @Published var exportError: String?
    
    private init() {
        // Get or create device ID
        if let storedID = UserDefaults.standard.string(forKey: "device_id") {
            self.deviceID = storedID
        } else {
            self.deviceID = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
            UserDefaults.standard.set(self.deviceID, forKey: "device_id")
        }
    }
    
    // MARK: - Authentication
    
    func authenticate() async {
        do {
            let response = try await apiClient.authenticateDevice(deviceID: deviceID)
            await MainActor.run {
                self.isAuthenticated = true
                // Store token if needed
                UserDefaults.standard.set(response.accessToken, forKey: "access_token")
            }
        } catch {
            await MainActor.run {
                self.isAuthenticated = false
                // Silently fail - backend is optional
                print("⚠️ Backend authentication failed (this is OK if backend is not running): \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Export
    
    func exportEvents(_ events: [ScratchEvent]) async -> Bool {
        guard !events.isEmpty else {
            await MainActor.run {
                self.exportError = "No events to export"
            }
            return false
        }
        
        do {
            let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
            let response = try await apiClient.exportEvents(
                deviceID: deviceID,
                events: events,
                appVersion: appVersion
            )
            
            await MainActor.run {
                if response.success {
                    self.lastExportDate = Date()
                    self.exportError = nil
                } else {
                    self.exportError = response.message
                }
            }
            
            return response.success
        } catch {
            await MainActor.run {
                let errorMsg: String
                if let apiError = error as? APIError {
                    switch apiError {
                    case .networkError(let err):
                        errorMsg = "Connection failed. Make sure backend server is running."
                    case .serverError(let code):
                        errorMsg = "Server error (code: \(code))"
                    case .invalidURL:
                        errorMsg = "Invalid server URL"
                    default:
                        errorMsg = error.localizedDescription
                    }
                } else {
                    errorMsg = error.localizedDescription
                }
                self.exportError = errorMsg
            }
            print("⚠️ Export failed: \(error)")
            return false
        }
    }
    
    // MARK: - Sync
    
    func syncEvents() async {
        // Get events that haven't been exported yet
        // This would integrate with your local data store
        // For now, this is a placeholder
    }
}

