//
//  ScratchTrackerWatchApp.swift
//  ScratchTracker WatchKit Extension
//
//  Main watchOS app entry point
//

import SwiftUI

@main
struct ScratchTrackerWatchApp: App {
    @StateObject private var detectionService = WatchDetectionService.shared
    @StateObject private var dataStore = WatchDataStore.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(detectionService)
                .environmentObject(dataStore)
        }
    }
}




