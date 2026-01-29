//
//  ProgressRing.swift
//  ScratchTracker
//
//  Apple Health-style progress ring component
//

import SwiftUI

struct ProgressRing: View {
    let value: Int
    let maxValue: Int
    let size: CGFloat
    
    private var progress: Double {
        min(Double(value) / Double(maxValue), 1.0)
    }
    
    var body: some View {
        ZStack {
            // Outer track
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 14)
            
            // Progress fill
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    Color.primaryBlue,
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)
            
            // Inner content
            VStack(spacing: 4) {
                Text("\(value)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text("MINUTES")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    ProgressRing(value: 42, maxValue: 60, size: 192)
        .padding()
}




