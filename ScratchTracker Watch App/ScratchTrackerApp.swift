//
//  ScratchTrackerApp.swift
//  ScratchTracker Watch App
//
//  Created by Noman on 28/01/2026.
//

import SwiftUI

@main
struct ScratchTracker_Watch_AppApp: App {
    @StateObject private var detectionService = WatchDetectionService.shared
    @StateObject private var dataStore = WatchDataStore.shared
    
    var body: some Scene {
        WindowGroup {
            WatchDashboardView()
                .environmentObject(detectionService)
                .environmentObject(dataStore)
        }
    }
}
