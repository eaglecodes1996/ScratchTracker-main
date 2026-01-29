//
//  WatchDataStore.swift
//  ScratchTracker WatchKit Extension
//
//  watchOS data store with iPhone sync capability
//

import Foundation
import WatchConnectivity
import Combine

class WatchDataStore: NSObject, ObservableObject {
    static let shared = WatchDataStore()
    
    @Published var events: [ScratchEvent] = []
    @Published var recentEvents: [ScratchEvent] = []
    
    private let eventsKey = "watch_scratch_events"
    private var wcSession: WCSession?
    
    var todayMinutes: Int {
        let today = Calendar.current.startOfDay(for: Date())
        let todayEvents = events.filter { Calendar.current.isDate($0.time, inSameDayAs: today) }
        let totalSeconds = todayEvents.reduce(0) { $0 + $1.duration }
        return Int(totalSeconds / 60)
    }
    
    override init() {
        super.init()
        loadEvents()
        setupWatchConnectivity()
    }
    
    // MARK: - Event Management
    
    func addEvent(_ event: ScratchEvent) {
        events.append(event)
        events.sort { $0.time > $1.time }  // Most recent first
        updateRecentEvents()
        saveEvents()
        syncToiPhone(event)
    }
    
    private func updateRecentEvents() {
        recentEvents = Array(events.prefix(5))
    }
    
    // MARK: - Persistence
    
    private func saveEvents() {
        if let encoded = try? JSONEncoder().encode(events) {
            UserDefaults.standard.set(encoded, forKey: eventsKey)
        }
    }
    
    private func loadEvents() {
        if let data = UserDefaults.standard.data(forKey: eventsKey),
           let decoded = try? JSONDecoder().decode([ScratchEvent].self, from: data) {
            events = decoded.sorted { $0.time > $1.time }
            updateRecentEvents()
        }
    }
    
    // MARK: - iPhone Sync
    
    private func setupWatchConnectivity() {
        guard WCSession.isSupported() else {
            print("⌚ WatchConnectivity not supported")
            return
        }
        
        wcSession = WCSession.default
        wcSession?.delegate = self
        wcSession?.activate()
    }
    
    private func syncToiPhone(_ event: ScratchEvent) {
        guard let session = wcSession, session.isReachable else {
            // Queue for later sync
            return
        }
        
        let eventData: [String: Any] = [
            "id": event.id.uuidString,
            "intensity": event.intensity.rawValue,
            "time": event.time.timeIntervalSince1970,
            "duration": event.duration
        ]
        
        session.sendMessage(["event": eventData], replyHandler: nil) { error in
            print("⌚ Sync error: \(error.localizedDescription)")
        }
    }
    
    func syncAllEventsToiPhone() {
        guard let session = wcSession, session.isReachable else {
            return
        }
        
        let eventsData = events.map { event in
            [
                "id": event.id.uuidString,
                "intensity": event.intensity.rawValue,
                "time": event.time.timeIntervalSince1970,
                "duration": event.duration
            ]
        }
        
        session.sendMessage(["events": eventsData], replyHandler: nil) { error in
            print("⌚ Bulk sync error: \(error.localizedDescription)")
        }
    }
}

// MARK: - WCSessionDelegate

extension WatchDataStore: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("⌚ WCSession activation error: \(error.localizedDescription)")
        } else {
            print("⌚ WCSession activated: \(activationState == .activated ? "activated" : "not activated")")
        }
    }
    
    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) {}
    #endif
}




