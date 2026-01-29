//
//  iPhoneWatchSync.swift
//  ScratchTracker
//
//  iPhone-side WatchConnectivity sync service
//

import Foundation
import WatchConnectivity
import Combine

class iPhoneWatchSync: NSObject, ObservableObject {
    static let shared = iPhoneWatchSync()
    
    @Published var isWatchConnected = false
    @Published var lastSyncTime: Date?
    
    private let dataStore = DataStore.shared
    private var wcSession: WCSession?
    
    override init() {
        super.init()
        setupWatchConnectivity()
    }
    
    private func setupWatchConnectivity() {
        guard WCSession.isSupported() else {
            return
        }
        
        wcSession = WCSession.default
        wcSession?.delegate = self
        wcSession?.activate()
    }
    
    func syncEventsToWatch() {
        guard let session = wcSession, session.isReachable else {
            return
        }
        
        let events = dataStore.events
        let eventsData = events.map { event in
            [
                "id": event.id.uuidString,
                "intensity": event.intensity.rawValue,
                "time": event.time.timeIntervalSince1970,
                "duration": event.duration
            ]
        }
        
        session.sendMessage(["events": eventsData], replyHandler: nil) { error in
            print("📱 Sync to watch error: \(error.localizedDescription)")
        }
    }
}

extension iPhoneWatchSync: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async {
            self.isWatchConnected = (activationState == .activated && session.isPaired && session.isWatchAppInstalled)
        }
        
        if let error = error {
            print("📱 WCSession activation error: \(error.localizedDescription)")
        }
    }
    
    func sessionDidBecomeInactive(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isWatchConnected = false
        }
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isWatchConnected = false
        }
        // Reactivate
        session.activate()
    }
    
    // Receive events from watch
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        if let eventData = message["event"] as? [String: Any] {
            handleWatchEvent(eventData)
        } else if let eventsData = message["events"] as? [[String: Any]] {
            for eventData in eventsData {
                handleWatchEvent(eventData)
            }
        }
    }
    
    private func handleWatchEvent(_ eventData: [String: Any]) {
        guard let idString = eventData["id"] as? String,
              let intensityString = eventData["intensity"] as? String,
              let timeInterval = eventData["time"] as? TimeInterval,
              let duration = eventData["duration"] as? Double else {
            return
        }
        
        let intensity = EventIntensity(rawValue: intensityString) ?? .mild
        let time = Date(timeIntervalSince1970: timeInterval)
        
        let event = ScratchEvent(
            intensity: intensity,
            time: time,
            duration: duration,
            id: UUID(uuidString: idString) ?? UUID()
        )
        
        DispatchQueue.main.async {
            self.dataStore.addEvent(event)
            self.lastSyncTime = Date()
            print("📱 Received event from watch: \(intensity.rawValue)")
        }
    }
}




