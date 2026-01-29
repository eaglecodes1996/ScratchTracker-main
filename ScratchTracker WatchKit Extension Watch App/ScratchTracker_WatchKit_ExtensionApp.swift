//
//  ScratchTracker_WatchKit_ExtensionApp.swift
//  ScratchTracker WatchKit Extension Watch App
//
//  Created by Noman on 28/01/2026.
//

import SwiftUI

@main
struct ScratchTracker_WatchKit_Extension_Watch_AppApp: App {
    @StateObject private var detectionService = WatchDetectionService.shared
    @StateObject private var dataStore = WatchDataStore.shared

    var body: some Scene {
        WindowGroup {
            // Use the root view that injects detection + datastore environment objects.
            WatchDashboardView()
                .environmentObject(detectionService)
                .environmentObject(dataStore)
        }
    }
}
