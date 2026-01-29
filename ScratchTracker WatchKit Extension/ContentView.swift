//
//  ContentView.swift
//  ScratchTracker WatchKit Extension
//
//  Main watchOS interface
//

import SwiftUI

/// Main watch UI for ScratchTracker.
/// Named uniquely to avoid collisions with Xcode template `ContentView` files in other watch targets.
struct WatchDashboardView: View {
    @EnvironmentObject var detectionService: WatchDetectionService
    @EnvironmentObject var dataStore: WatchDataStore
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    // Status Card
                    VStack(spacing: 8) {
                        HStack {
                            Circle()
                                .fill(detectionService.isMonitoring ? Color.green : Color.gray)
                                .frame(width: 8, height: 8)
                            
                            Text(detectionService.isMonitoring ? "MONITORING" : "STOPPED")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.secondary)
                        }
                        
                        // Today's total
                        Text("\(dataStore.todayMinutes)m")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                        
                        Text("Today")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.15))
                    .cornerRadius(12)
                    
                    // Recent Events
                    if !dataStore.recentEvents.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Recent")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.secondary)
                            
                            ForEach(dataStore.recentEvents.prefix(3)) { event in
                                HStack {
                                    Circle()
                                        .fill(event.intensity.color)
                                        .frame(width: 6, height: 6)
                                    
                                    Text(event.intensity.rawValue)
                                        .font(.system(size: 11))
                                    
                                    Spacer()
                                    
                                    Text(event.timeString)
                                        .font(.system(size: 10))
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding()
                        .background(Color.gray.opacity(0.15))
                        .cornerRadius(12)
                    }
                    
                    // Control Button
                    Button(action: {
                        if detectionService.isMonitoring {
                            detectionService.stopMonitoring()
                        } else {
                            detectionService.startMonitoring()
                        }
                    }) {
                        HStack {
                            Image(systemName: detectionService.isMonitoring ? "stop.circle.fill" : "play.circle.fill")
                            Text(detectionService.isMonitoring ? "Stop" : "Start")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(detectionService.isMonitoring ? Color.red : Color.blue)
                        .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                }
                .padding()
            }
            .navigationTitle("ScratchTracker")
        }
    }
}

#Preview {
    WatchDashboardView()
        .environmentObject(WatchDetectionService.shared)
        .environmentObject(WatchDataStore.shared)
}

