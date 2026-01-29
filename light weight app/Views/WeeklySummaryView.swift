//
//  WeeklySummaryView.swift
//  ScratchTracker
//
//  Weekly summary view with charts and insights
//

import SwiftUI

struct WeeklySummaryView: View {
    @StateObject private var dataStore = DataStore.shared
    @State private var selectedPeriod: DataStore.TimePeriod = .week
    
    private var weeklyData: [(day: String, value: Double)] {
        dataStore.getWeeklyData()
    }
    
    private var periodStats: (totalEvents: Int, totalDuration: Double, avgDaily: Double) {
        dataStore.getStatsForPeriod(selectedPeriod)
    }
    
    private var intensityStats: (high: Int, mild: Int, localized: Int) {
        dataStore.getIntensityStats()
    }
    
    private var totalDurationString: String {
        let totalSeconds = Int(periodStats.totalDuration)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return "\(minutes)m \(seconds)s"
    }
    
    private var avgDailyString: String {
        let avgSeconds = Int(periodStats.avgDaily)
        let minutes = avgSeconds / 60
        let seconds = avgSeconds % 60
        return "\(minutes)m \(seconds)s"
    }
    
    private var vsLastPeriod: String {
        // Calculate comparison with previous period
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let currentStart: Date
        let previousStart: Date
        
        switch selectedPeriod {
        case .week:
            currentStart = calendar.date(byAdding: .day, value: -7, to: today) ?? today
            previousStart = calendar.date(byAdding: .day, value: -14, to: today) ?? today
        case .month:
            currentStart = calendar.date(byAdding: .month, value: -1, to: today) ?? today
            previousStart = calendar.date(byAdding: .month, value: -2, to: today) ?? today
        case .year:
            currentStart = calendar.date(byAdding: .year, value: -1, to: today) ?? today
            previousStart = calendar.date(byAdding: .year, value: -2, to: today) ?? today
        }
        
        let currentEvents = dataStore.events.filter { $0.time >= currentStart && $0.time < today }
        let previousEvents = dataStore.events.filter { $0.time >= previousStart && $0.time < currentStart }
        
        let currentDuration = currentEvents.reduce(0) { $0 + $1.duration }
        let previousDuration = previousEvents.reduce(0) { $0 + $1.duration }
        
        guard previousDuration > 0 else { return "N/A" }
        
        let change = ((currentDuration - previousDuration) / previousDuration) * 100
        let sign = change >= 0 ? "+" : ""
        return "\(sign)\(Int(change))% vs last \(selectedPeriod.rawValue.lowercased())"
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
                            Button(action: {}) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Text("Weekly Summary")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            Button(action: {}) {
                                Image(systemName: "calendar")
                                    .font(.system(size: 20))
                                    .foregroundColor(.primaryBlue)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(UIColor.systemBackground))
                        
                        // Segmented Control
                        HStack(spacing: 4) {
                            ForEach(DataStore.TimePeriod.allCases, id: \.self) { period in
                                Button(action: {
                                    selectedPeriod = period
                                }) {
                                    Text(period.rawValue)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(selectedPeriod == period ? .primaryBlue : .secondary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(
                                            selectedPeriod == period ?
                                            Color(UIColor.systemBackground) :
                                            Color.clear
                                        )
                                        .cornerRadius(8)
                                }
                            }
                        }
                        .padding(4)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(12)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        
                        // Main Chart Section
                        VStack(spacing: 0) {
                            VStack(alignment: .leading, spacing: 16) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("SCRATCH DURATION")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(.secondary)
                                        .tracking(1)
                                    
                                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                                        Text(totalDurationString)
                                            .font(.system(size: 32, weight: .bold, design: .rounded))
                                            .foregroundColor(.primary)
                                        
                                        Text(vsLastPeriod)
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundColor(vsLastPeriod.contains("-") ? .red : .green)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background((vsLastPeriod.contains("-") ? Color.red : Color.green).opacity(0.1))
                                            .cornerRadius(12)
                                    }
                                    
                                    Text(dateRangeString)
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                }
                                
                                // Bar Chart
                                HStack(alignment: .bottom, spacing: 12) {
                                    ForEach(weeklyData, id: \.day) { data in
                                        VStack(spacing: 8) {
                                            GeometryReader { geometry in
                                                VStack {
                                                    Spacer()
                                                    
                                                    RoundedRectangle(cornerRadius: 4)
                                                        .fill(isToday(day: data.day) ? Color.primaryBlue : Color.primaryBlue.opacity(0.2))
                                                        .frame(height: max(geometry.size.height * data.value, 4))
                                                        .shadow(
                                                            color: isToday(day: data.day) ? Color.primaryBlue.opacity(0.3) : Color.clear,
                                                            radius: 6,
                                                            y: -2
                                                        )
                                                }
                                            }
                                            
                                            Text(data.day)
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(isToday(day: data.day) ? .primaryBlue : .secondary)
                                        }
                                    }
                                }
                                .frame(height: 120)
                            }
                            .padding(24)
                        }
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(16)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 24)
                        
                        // Weekly Insights Section
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Weekly Insights")
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                Button("Details") {
                                    // Show details
                                }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.primaryBlue)
                            }
                            .padding(.horizontal, 16)
                            
                            // Stats Grid
                            VStack(spacing: 12) {
                                HStack(spacing: 12) {
                                    InsightCard(
                                        icon: "timer",
                                        iconColor: .primaryBlue,
                                        title: "Avg Daily",
                                        value: avgDailyString,
                                        trend: nil,
                                        trendColor: nil
                                    )
                                    
                                    InsightCard(
                                        icon: "chart.bar.fill",
                                        iconColor: .green,
                                        title: "Total Events",
                                        value: "\(periodStats.totalEvents)",
                                        trend: nil,
                                        trendColor: nil
                                    )
                                }
                                
                                InsightCard(
                                    icon: "moon.fill",
                                    iconColor: .orange,
                                    title: "Peak Intensity Time",
                                    value: dataStore.getPeakIntensityTime() ?? "No data",
                                    subtitle: intensityStats.high > 0 ? "High: \(intensityStats.high), Mild: \(intensityStats.mild)" : "Start monitoring to see patterns",
                                    badge: intensityStats.high > 0 ? "Active" : nil
                                )
                            }
                            .padding(.horizontal, 16)
                        }
                        .padding(.vertical, 8)
                        
                        // Health Tip Banner
                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.primaryBlue)
                                    .frame(width: 40, height: 40)
                                
                                Image(systemName: "lightbulb.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Daily Insight")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.primaryBlue)
                                
                                Text(generateInsight())
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(16)
                        .background(Color.primaryBlue.opacity(0.1))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.primaryBlue.opacity(0.2), lineWidth: 1)
                        )
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                        
                        // Privacy Note
                        VStack(spacing: 8) {
                            HStack(spacing: 6) {
                                Image(systemName: "lock.shield.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                                
                                Text("ON-DEVICE PROCESSING")
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(.secondary)
                                    .tracking(1)
                            }
                            
                            Text("Scratch data is analyzed locally using Core ML and motion sensors.\nYour data never leaves this device.")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(2)
                        }
                        .padding(.vertical, 32)
                        
                        // Bottom spacer
                        Spacer()
                            .frame(height: 80)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            dataStore.updateDailyStats()
        }
        .onChange(of: selectedPeriod) { _ in
            dataStore.updateDailyStats()
        }
    }
    
    // MARK: - Helper Functions
    
    private var dateRangeString: String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        
        let startDate: Date
        switch selectedPeriod {
        case .week:
            startDate = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        case .month:
            startDate = calendar.date(byAdding: .month, value: -1, to: today) ?? today
        case .year:
            startDate = calendar.date(byAdding: .year, value: -1, to: today) ?? today
        }
        
        return "\(formatter.string(from: startDate)) - \(formatter.string(from: today))"
    }
    
    private func isToday(day: String) -> Bool {
        let calendar = Calendar.current
        let today = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: today) == day
    }
    
    private func generateInsight() -> String {
        let stats = intensityStats
        let peakTime = dataStore.getPeakIntensityTime()
        
        if stats.high > 0 && peakTime != nil {
            return "Your scratching shows \(stats.high) high-intensity events this \(selectedPeriod.rawValue.lowercased()). Peak activity around \(peakTime ?? "various times"). Consider tracking triggers to identify patterns."
        } else if periodStats.totalEvents > 0 {
            return "You've tracked \(periodStats.totalEvents) events this \(selectedPeriod.rawValue.lowercased()). Keep monitoring to identify patterns and triggers."
        } else {
            return "Start monitoring to see insights about your scratching patterns. The app will track events automatically when detection is enabled."
        }
    }
}

struct InsightCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    var trend: String? = nil
    var trendColor: Color? = nil
    var subtitle: String? = nil
    var badge: String? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(iconColor)
                    
                    Text(title)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.secondary)
                        .tracking(1)
                }
                
                Spacer()
                
                if let badge = badge {
                    Text(badge)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            
            if let subtitle = subtitle {
                HStack {
                    Text(value)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(subtitle)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.trailing)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(value)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    if let trend = trend, let trendColor = trendColor {
                        HStack(spacing: 4) {
                            Image(systemName: trend.hasPrefix("-") ? "arrow.down" : "arrow.up")
                                .font(.system(size: 10))
                                .foregroundColor(trendColor)
                            
                            Text(trend)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(trendColor)
                        }
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.1), lineWidth: 1)
        )
    }
}

#Preview {
    WeeklySummaryView()
}

