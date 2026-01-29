//
//  InsightsView.swift
//  ScratchTracker
//
//  Insights and analytics view
//

import SwiftUI

struct InsightsView: View {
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
                            
                            Text("Insights")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            Button(action: {}) {
                                Image(systemName: "chart.bar.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.primaryBlue)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(UIColor.systemBackground))
                        
                        VStack(spacing: 24) {
                            Text("Insights coming soon...")
                                .font(.system(size: 16))
                                .foregroundColor(.secondary)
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

#Preview {
    InsightsView()
}




