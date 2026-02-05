//
//  LevelCompleteView.swift
//  DF835
//

import SwiftUI

struct LevelResult {
    let passed: Bool
    let hits: Int
    let total: Int
    let streak: Int
    let shardsEarned: Int
    
    var accuracy: Double {
        guard total > 0 else { return 0 }
        return Double(hits) / Double(total) * 100
    }
}

struct LevelCompleteView: View {
    let result: LevelResult
    let onContinue: () -> Void
    let onRetry: () -> Void
    
    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.85)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                // Result icon
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: result.passed ?
                                    [Color.softGold.opacity(0.3), Color.clear] :
                                    [Color.red.opacity(0.3), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 80
                            )
                        )
                        .frame(width: 160, height: 160)
                    
                    Image(systemName: result.passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(result.passed ? .softGold : .red)
                }
                
                // Title
                Text(result.passed ? "Level Complete!" : "Try Again")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.textPrimary)
                
                // Stats
                VStack(spacing: 16) {
                    HStack(spacing: 30) {
                        ResultStat(
                            icon: "target",
                            label: "Accuracy",
                            value: String(format: "%.0f%%", result.accuracy)
                        )
                        
                        ResultStat(
                            icon: "flame.fill",
                            label: "Streak",
                            value: "\(result.streak)"
                        )
                    }
                    
                    if result.passed && result.shardsEarned > 0 {
                        HStack(spacing: 8) {
                            Image(systemName: "rhombus.fill")
                                .foregroundColor(.softGold)
                            
                            Text("+\(result.shardsEarned) Shards")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(.softGold)
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 24)
                        .background(Color.softGold.opacity(0.15))
                        .clipShape(Capsule())
                    }
                }
                
                Spacer()
                
                // Buttons
                VStack(spacing: 12) {
                    if result.passed {
                        Button("Continue") {
                            onContinue()
                        }
                        .buttonStyle(EmberButtonStyle())
                    }
                    
                    Button(result.passed ? "Retry" : "Try Again") {
                        onRetry()
                    }
                    .buttonStyle(EmberButtonStyle(isPrimary: !result.passed))
                }
                .padding(.horizontal, AppTheme.padding)
                .padding(.bottom, 40)
            }
        }
    }
}

struct ResultStat: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.emberOrange)
            
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)
            
            Text(label)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.textSecondary)
        }
        .frame(width: 100)
    }
}
