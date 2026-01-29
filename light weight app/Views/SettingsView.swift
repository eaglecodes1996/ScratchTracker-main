//
//  SettingsView.swift
//  ScratchTracker
//
//  Settings and configuration view
//

import SwiftUI

struct SettingsView: View {
    @State private var isDetectionEnabled = true
    @State private var samplingRate: SamplingRate = .medium
    @State private var sensitivity: Double = 65
    @State private var dailyLimit: String = "15"
    @StateObject private var backendService = BackendService.shared
    @State private var isExporting = false
    @State private var exportMessage: String?
    
    enum SamplingRate: String, CaseIterable {
        case low = "Low"
        case medium = "Med"
        case high = "High"
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Top Navigation Bar
                        HStack {
                            Button(action: {}) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Text("Settings & Config")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            Button(action: {}) {
                                Image(systemName: "info.circle")
                                    .font(.system(size: 20))
                                    .foregroundColor(.primaryBlue)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color(UIColor.systemBackground))
                        
                        VStack(spacing: 24) {
                            // General Section
                            SettingsSection(title: "General") {
                                SettingsRow(
                                    icon: "waveform",
                                    iconColor: .primaryBlue,
                                    title: "Enable Detection",
                                    trailing: {
                                        Toggle("", isOn: $isDetectionEnabled)
                                            .labelsHidden()
                                    }
                                )
                            }
                            
                            // Sensor Configuration Section
                            SettingsSection(title: "Sensor Configuration") {
                                VStack(spacing: 0) {
                                    // Sampling Rate
                                    VStack(spacing: 12) {
                                        HStack(spacing: 12) {
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 8)
                                                    .fill(Color.green)
                                                    .frame(width: 32, height: 32)
                                                
                                                Image(systemName: "waveform")
                                                    .font(.system(size: 18))
                                                    .foregroundColor(.white)
                                            }
                                            
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text("Sampling Rate")
                                                    .font(.system(size: 16, weight: .medium))
                                                    .foregroundColor(.primary)
                                                
                                                Text("Core ML inference frequency")
                                                    .font(.system(size: 12))
                                                    .foregroundColor(.secondary)
                                            }
                                            
                                            Spacer()
                                        }
                                        
                                        HStack(spacing: 4) {
                                            ForEach(SamplingRate.allCases, id: \.self) { rate in
                                                Button(action: {
                                                    samplingRate = rate
                                                }) {
                                                    Text(rate.rawValue)
                                                        .font(.system(size: 14, weight: .medium))
                                                        .foregroundColor(samplingRate == rate ? .primary : .secondary)
                                                        .frame(maxWidth: .infinity)
                                                        .padding(.vertical, 6)
                                                        .background(
                                                            samplingRate == rate ?
                                                            Color(UIColor.systemBackground) :
                                                            Color.clear
                                                        )
                                                        .cornerRadius(6)
                                                }
                                            }
                                        }
                                        .padding(4)
                                        .background(Color.gray.opacity(0.1))
                                        .cornerRadius(8)
                                    }
                                    .padding(16)
                                    .overlay(
                                        Rectangle()
                                            .frame(height: 1)
                                            .foregroundColor(Color.gray.opacity(0.1)),
                                        alignment: .bottom
                                    )
                                    
                                    // Sensitivity Threshold
                                    VStack(spacing: 16) {
                                        HStack(spacing: 12) {
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 8)
                                                    .fill(Color.orange)
                                                    .frame(width: 32, height: 32)
                                                
                                                Image(systemName: "slider.horizontal.3")
                                                    .font(.system(size: 18))
                                                    .foregroundColor(.white)
                                            }
                                            
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text("Sensitivity Threshold")
                                                    .font(.system(size: 16, weight: .medium))
                                                    .foregroundColor(.primary)
                                                
                                                Text("Adjust for false positive reduction")
                                                    .font(.system(size: 12))
                                                    .foregroundColor(.secondary)
                                            }
                                            
                                            Spacer()
                                        }
                                        
                                        VStack(spacing: 8) {
                                            Slider(value: $sensitivity, in: 0...100)
                                                .tint(.primaryBlue)
                                            
                                            HStack {
                                                Text("Broad")
                                                    .font(.system(size: 10, weight: .bold))
                                                    .foregroundColor(.secondary)
                                                
                                                Spacer()
                                                
                                                Text("Precise")
                                                    .font(.system(size: 10, weight: .bold))
                                                    .foregroundColor(.secondary)
                                            }
                                        }
                                    }
                                    .padding(16)
                                }
                            }
                            
                            // Monitoring Goals Section
                            SettingsSection(title: "Monitoring Goals") {
                                SettingsRow(
                                    icon: "timer",
                                    iconColor: .pink,
                                    title: "Daily Limit",
                                    trailing: {
                                        HStack(spacing: 8) {
                                            TextField("", text: $dailyLimit)
                                                .keyboardType(.numberPad)
                                                .frame(width: 60)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(Color.gray.opacity(0.1))
                                                .cornerRadius(8)
                                                .multilineTextAlignment(.center)
                                                .font(.system(size: 16, weight: .bold))
                                                .foregroundColor(.primaryBlue)
                                            
                                            Text("min")
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                )
                            }
                            
                            // Backend Integration Section
                            SettingsSection(title: "Backend Integration") {
                                VStack(spacing: 12) {
                                    Button(action: {
                                        Task {
                                            isExporting = true
                                            exportMessage = nil
                                            
                                            // Get events to export from DataStore
                                            let events = DataStore.shared.getUnexportedEvents()
                                            
                                            if events.isEmpty {
                                                await MainActor.run {
                                                    isExporting = false
                                                    exportMessage = "No events to export"
                                                }
                                                return
                                            }
                                            
                                            let success = await backendService.exportEvents(events)
                                            
                                            await MainActor.run {
                                                isExporting = false
                                                if success {
                                                    exportMessage = "\(events.count) events exported successfully!"
                                                } else {
                                                    exportMessage = backendService.exportError ?? "Export failed"
                                                }
                                            }
                                        }
                                    }) {
                                        HStack {
                                            if isExporting {
                                                ProgressView()
                                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                            } else {
                                                Image(systemName: "doc.text")
                                                    .font(.system(size: 18))
                                            }
                                            
                                            Text(isExporting ? "Exporting..." : "Export to Backend")
                                                .font(.system(size: 16, weight: .bold))
                                        }
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 16)
                                        .background(isExporting ? Color.gray : Color.primaryBlue)
                                        .cornerRadius(12)
                                        .shadow(color: Color.primaryBlue.opacity(0.2), radius: 8, y: 4)
                                    }
                                    .disabled(isExporting)
                                    
                                    if let message = exportMessage {
                                        Text(message)
                                            .font(.system(size: 12))
                                            .foregroundColor(message.contains("success") ? .green : .red)
                                            .padding(.horizontal, 8)
                                    }
                                    
                                    if let lastExport = backendService.lastExportDate {
                                        Text("Last exported: \(lastExport, style: .relative)")
                                            .font(.system(size: 11))
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Button(action: {
                                        // Sync to HealthKit
                                    }) {
                                        HStack {
                                            Image(systemName: "icloud.and.arrow.up")
                                                .font(.system(size: 18))
                                            
                                            Text("Sync to HealthKit")
                                                .font(.system(size: 16, weight: .bold))
                                        }
                                        .foregroundColor(.primary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 16)
                                        .background(Color(UIColor.secondarySystemGroupedBackground))
                                        .cornerRadius(12)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                        )
                                    }
                                }
                            }
                            
                            // Privacy Footer
                            VStack(spacing: 12) {
                                HStack(spacing: 8) {
                                    Image(systemName: "checkmark.shield.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(.green)
                                    
                                    Text("PRIVACY GUARANTEED")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.secondary)
                                        .tracking(1)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(20)
                                
                                Text("All sensor processing and Core ML inference is performed locally on your device. Your motion data never leaves your phone unless you manually export it.")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .lineSpacing(4)
                                
                                Text("v2.4.0 (CoreML 5.0)")
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(.secondary.opacity(0.5))
                            }
                            .padding(.vertical, 32)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 24)
                        
                        // Bottom spacer
                        Spacer()
                            .frame(height: 80)
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

struct SettingsSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(2)
                .padding(.horizontal, 4)
            
            VStack(spacing: 0) {
                content
            }
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.1), lineWidth: 1)
            )
        }
    }
}

struct SettingsRow<Trailing: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    let trailing: Trailing
    
    init(icon: String, iconColor: Color, title: String, @ViewBuilder trailing: () -> Trailing) {
        self.icon = icon
        self.iconColor = iconColor
        self.title = title
        self.trailing = trailing()
    }
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(iconColor)
                    .frame(width: 32, height: 32)
                
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(.white)
            }
            
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
            
            trailing
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    SettingsView()
}

