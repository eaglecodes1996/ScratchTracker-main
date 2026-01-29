//
//  APIClient.swift
//  ScratchTracker
//
//  API client for backend communication
//

import Foundation

enum APIError: Error {
    case invalidURL
    case noData
    case decodingError
    case serverError(Int)
    case networkError(Error)
}

class APIClient {
    static let shared = APIClient()
    
    private let baseURL: String
    private let session: URLSession
    
    private init() {
        // IMPORTANT: Network connection strategy to avoid IPv6/IPv4 ambiguity
        //
        // Problem: iOS Simulator tries IPv6 (::1) first, then falls back to IPv4 (127.0.0.1)
        // If backend only listens on IPv4, you get ECONNREFUSED errors on ::1
        //
        // Solution:
        // 1. Backend binds to 0.0.0.0 (supports both IPv4 and IPv6) - see start_server.sh
        // 2. iOS uses explicit IP addresses to avoid localhost resolution ambiguity
        // 3. Simulator uses 127.0.0.1 (IPv4) explicitly to skip IPv6 attempt
        // 4. Physical device uses Mac's local network IP
        //
        // Using NetworkConfig for environment-based configuration (DEBUG vs RELEASE)
        self.baseURL = NetworkConfig.baseURL
        
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 10
        configuration.timeoutIntervalForResource = 20
        configuration.waitsForConnectivity = false
        configuration.allowsCellularAccess = false
        
        // Network service type for optimal performance
        // Using .default avoids aggressive connection optimization that causes
        // SO_CONNECTION_IDLE warnings on localhost connections
        configuration.networkServiceType = .default
        
        // Note: SO_CONNECTION_IDLE warnings are harmless iOS network stack messages
        // They occur because localhost connections don't support certain socket options
        // The connection works fine despite these warnings
        
        self.session = URLSession(configuration: configuration)
    }
    
    // MARK: - Authentication
    
    func authenticateDevice(deviceID: String) async throws -> AuthResponse {
        guard let url = URL(string: "\(baseURL)/auth/device") else {
            throw APIError.invalidURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 5  // Quick timeout
        
        let body = ["device_id": deviceID]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "APIClient", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode)
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(AuthResponse.self, from: data)
    }
    
    // MARK: - Export
    
    func exportEvents(deviceID: String, events: [ScratchEvent], appVersion: String? = nil) async throws -> ExportResponse {
        let url = URL(string: "\(baseURL)/export")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let exportEvents = events.map { event in
            ScratchEventExport(
                id: event.id.uuidString,
                intensity: event.intensity.rawValue,
                timestamp: event.time,
                duration: event.duration,
                confidence: nil
            )
        }
        
        let body = ExportRequest(
            deviceId: deviceID,
            events: exportEvents,
            appVersion: appVersion
        )
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        request.httpBody = try encoder.encode(body)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "APIClient", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode)
        }
        
        let decoder = JSONDecoder()
        return try decoder.decode(ExportResponse.self, from: data)
    }
    
    // MARK: - Events
    
    func getEvents(deviceID: String, startDate: Date? = nil, endDate: Date? = nil, page: Int = 1, pageSize: Int = 50) async throws -> EventListResponse {
        var components = URLComponents(string: "\(baseURL)/events")!
        var queryItems = [URLQueryItem(name: "device_id", value: deviceID)]
        
        if let startDate = startDate {
            let formatter = ISO8601DateFormatter()
            queryItems.append(URLQueryItem(name: "start_date", value: formatter.string(from: startDate)))
        }
        
        if let endDate = endDate {
            let formatter = ISO8601DateFormatter()
            queryItems.append(URLQueryItem(name: "end_date", value: formatter.string(from: endDate)))
        }
        
        queryItems.append(URLQueryItem(name: "page", value: "\(page)"))
        queryItems.append(URLQueryItem(name: "page_size", value: "\(pageSize)"))
        
        components.queryItems = queryItems
        
        guard let url = components.url else {
            throw APIError.invalidURL
        }
        
        let request = URLRequest(url: url)
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "APIClient", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode)
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(EventListResponse.self, from: data)
    }
    
    // MARK: - Statistics
    
    func getStats(deviceID: String, days: Int = 7) async throws -> StatsResponse {
        var components = URLComponents(string: "\(baseURL)/stats")!
        components.queryItems = [
            URLQueryItem(name: "device_id", value: deviceID),
            URLQueryItem(name: "days", value: "\(days)")
        ]
        
        guard let url = components.url else {
            throw APIError.invalidURL
        }
        
        let request = URLRequest(url: url)
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "APIClient", code: -1))
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(httpResponse.statusCode)
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(StatsResponse.self, from: data)
    }
}

// MARK: - Response Models

struct AuthResponse: Codable {
    let accessToken: String
    let tokenType: String
    let userId: String
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
        case userId = "user_id"
    }
}

struct ExportRequest: Codable {
    let deviceId: String
    let events: [ScratchEventExport]
    let appVersion: String?
    
    enum CodingKeys: String, CodingKey {
        case deviceId = "device_id"
        case events
        case appVersion = "app_version"
    }
}

struct ScratchEventExport: Codable {
    let id: String
    let intensity: String
    let timestamp: Date
    let duration: Double
    let confidence: Double?
}

struct ExportResponse: Codable {
    let success: Bool
    let eventsExported: Int
    let message: String
    
    enum CodingKeys: String, CodingKey {
        case success
        case eventsExported = "events_exported"
        case message
    }
}

struct EventListResponse: Codable {
    let events: [ScratchEventResponse]
    let total: Int
    let page: Int
    let pageSize: Int
    
    enum CodingKeys: String, CodingKey {
        case events
        case total
        case page
        case pageSize = "page_size"
    }
}

struct ScratchEventResponse: Codable {
    let id: String
    let intensity: String
    let timestamp: Date
    let duration: Double
    let confidence: Double?
}

struct StatsResponse: Codable {
    let totalEvents: Int
    let totalDuration: Double
    let averageDailyEvents: Double
    let averageDailyDuration: Double
    let highIntensityPercentage: Double
    let weeklyTrend: [DailyStatResponse]
    
    enum CodingKeys: String, CodingKey {
        case totalEvents = "total_events"
        case totalDuration = "total_duration"
        case averageDailyEvents = "average_daily_events"
        case averageDailyDuration = "average_daily_duration"
        case highIntensityPercentage = "high_intensity_percentage"
        case weeklyTrend = "weekly_trend"
    }
}

struct DailyStatResponse: Codable {
    let date: Date
    let totalEvents: Int
    let totalDuration: Double
    let highIntensityCount: Int
    let mildIntensityCount: Int
    let localizedCount: Int
    let goalMinutes: Int
    let goalAchieved: Bool
    
    enum CodingKeys: String, CodingKey {
        case date
        case totalEvents = "total_events"
        case totalDuration = "total_duration"
        case highIntensityCount = "high_intensity_count"
        case mildIntensityCount = "mild_intensity_count"
        case localizedCount = "localized_count"
        case goalMinutes = "goal_minutes"
        case goalAchieved = "goal_achieved"
    }
}

