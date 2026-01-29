//
//  DashboardView.swift
//  ScratchTracker
//
//  Main dashboard view with progress ring and today's events
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var dataStore = DataStore.shared
    @StateObject private var detectionService = ScratchDetectionService.shared
    @EnvironmentObject var watchSync: iPhoneWatchSync
    @State private var refreshTimer: Timer?
    
    private var dailyStats: DailyStats {
        dataStore.dailyStats ?? DailyStats(minutes: 0, goal: 60, percentage: 0.0, vsYesterday: 1.0)
    }
    
    private var todayEvents: [ScratchEvent] {
        dataStore.getEvents(for: Date())
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Top App Bar
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.primaryBlue)
                            
                            Spacer()
                            
                            Text("Dashboard")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            // Watch connection indicator
                            if watchSync.isWatchConnected {
                                Image(systemName: "applewatch")
                                    .font(.system(size: 20))
                                    .foregroundColor(.green)
                            } else {
                                Button(action: {}) {
                                    Image(systemName: "shield.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(.primaryBlue)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(UIColor.systemBackground))
                        
                        // Progress Ring Section
                        VStack(spacing: 24) {
                            ProgressRing(value: dailyStats.minutes, maxValue: dailyStats.goal, size: 192)
                            
                            // Daily Scratch Intensity
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Daily Scratch Intensity")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.primary)
                                    
                                    Spacer()
                                    
                                    Text("Goal: \(dailyStats.goal)m")
                                        .font(.system(size: 14))
                                        .foregroundColor(.primary)
                                }
                                
                                GeometryReader { geometry in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.gray.opacity(0.2))
                                        
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.primaryBlue)
                                            .frame(width: geometry.size.width * dailyStats.percentage)
                                    }
                                }
                                .frame(height: 8)
                                
                                Text("\(Int(dailyStats.vsYesterday * 100))% of yesterday's level")
                                    .font(.system(size: 14))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.vertical, 32)
                        
                        // System Status Panel
                        VStack(spacing: 0) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("System Status")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.primary)
                                    
                                    Text(detectionService.isMonitoring ? "Core ML Monitoring Active" : "Monitoring Inactive")
                                        .font(.system(size: 16))
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Button(action: {
                                    if detectionService.isMonitoring {
                                        detectionService.stopMonitoring()
                                    } else {
                                        detectionService.startMonitoring()
                                    }
                                }) {
                                    HStack(spacing: 8) {
                                        Circle()
                                            .fill(Color.primaryBlue)
                                            .frame(width: 8, height: 8)
                                            .opacity(detectionService.isMonitoring ? 1 : 0.3)
                                        
                                        Text(detectionService.isMonitoring ? "LIVE" : "START")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(.primaryBlue)
                                            .tracking(1)
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.primaryBlue.opacity(0.1))
                                .cornerRadius(20)
                            }
                            .padding(20)
                        }
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        
                        // Today's Events Section
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Text("Today's Events")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                            Button("Add Test Event") {
                                // Add a test event for demonstration
                                let testEvent = ScratchEvent(
                                    intensity: [.high, .mild, .localized].randomElement() ?? .mild,
                                    time: Date(),
                                    duration: TimeInterval.random(in: 2...15)
                                )
                                dataStore.addEvent(testEvent)
                            }
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.primaryBlue)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            
                            if todayEvents.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "hand.raised.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(.secondary.opacity(0.5))
                                    
                                    Text("No events today")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.secondary)
                                    
                                    Text("Events will appear here when detected")
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.center)
                                }
                                .padding(.vertical, 40)
                            } else {
                                VStack(spacing: 2) {
                                    ForEach(todayEvents) { event in
                                        EventRow(event: event)
                                    }
                                }
                                .padding(.horizontal, 8)
                            }
                        }
                        .padding(.top, 24)
                        
                        // Privacy Footer
                        VStack(spacing: 8) {
                            HStack(spacing: 8) {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                                
                                Text("PRIVACY PROTECTED")
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(.secondary)
                                    .tracking(2)
                            }
                            
                            Text("Motion data is processed locally on this device.\nNo audio or video is recorded.")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                        }
                        .padding(.vertical, 32)
                        
                        // Bottom spacer for tab bar
                        Spacer()
                            .frame(height: 80)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            // Start monitoring on app launch
            if !detectionService.isMonitoring {
                detectionService.startMonitoring()
            }
            
            // Refresh stats every 5 seconds
            refreshTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { _ in
                dataStore.updateDailyStats()
            }
        }
        .onDisappear {
            refreshTimer?.invalidate()
        }
    }
}

struct EventRow: View {
    let event: ScratchEvent
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(event.intensity == .high ? Color.primaryBlue.opacity(0.1) : Color.gray.opacity(0.1))
                    .frame(width: 48, height: 48)
                
                Image(systemName: event.intensity.icon)
                    .font(.system(size: 20))
                    .foregroundColor(event.intensity == .high ? .primaryBlue : .secondary)
            }
            
            // Event details
            VStack(alignment: .leading, spacing: 4) {
                Text(event.intensity.rawValue)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text("\(event.timeString) • \(event.durationString)")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Intensity indicator
            Circle()
                .fill(event.intensity.color)
                .frame(width: 12, height: 12)
                .shadow(color: event.intensity.color.opacity(0.5), radius: 4)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

#Preview {
    DashboardView()
}

