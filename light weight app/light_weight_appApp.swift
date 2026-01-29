//
//  light_weight_appApp.swift
//  light weight app
//
//  Created by Noman on 28/01/2026.
//

import SwiftUI

@main
struct light_weight_appApp: App {
    @StateObject private var watchSync = iPhoneWatchSync.shared
    
    init() {
        // Initialize watch sync on app launch
        _ = iPhoneWatchSync.shared
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(watchSync)
        }
    }
}
