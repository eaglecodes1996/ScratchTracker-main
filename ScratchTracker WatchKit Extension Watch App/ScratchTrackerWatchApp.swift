//
//  ScratchTrackerWatchApp.swift
//  ScratchTracker WatchKit Extension
//
//  Main watchOS app entry point
//

import SwiftUI

/// NOTE:
/// This file used to declare an `@main` app entry point, but this target already has
/// `ScratchTracker_WatchKit_ExtensionApp.swift` as its single `@main`.
/// Having two `@main` types in the same module causes:
/// `'main' attribute can only apply to one type in a module`
///
/// Keep this as a helper root view if you want, but it must NOT be `@main`.
struct ScratchTrackerWatchRootView: View {
    @StateObject private var detectionService = WatchDetectionService.shared
    @StateObject private var dataStore = WatchDataStore.shared

    var body: some View {
        WatchDashboardView()
            .environmentObject(detectionService)
            .environmentObject(dataStore)
    }
}

