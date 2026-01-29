//
//  ContentView.swift
//  ScratchTracker
//
//  Main navigation container with tab bar
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var watchSync: iPhoneWatchSync
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .environmentObject(watchSync)
                .tabItem {
                    Label("Today", systemImage: "house.fill")
                }
                .tag(0)
            
            WeeklySummaryView()
                .tabItem {
                    Label("History", systemImage: "calendar")
                }
                .tag(1)
            
            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "chart.bar.fill")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .accentColor(Color.primaryBlue)
    }
}

#Preview {
    ContentView()
}
