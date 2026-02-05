//
//  Theme.swift
//  DF835
//

import SwiftUI

// MARK: - App Colors
extension Color {
    // Primary colors from Assets
    static let deepCharcoal = Color("DeepCharcoal")
    static let emberOrange = Color("EmberOrange")
    static let softGold = Color("SoftGold")
    
    // Text colors
    static let textPrimary = Color.white.opacity(0.95)
    static let textSecondary = Color.white.opacity(0.7)
    static let cardBackground = Color.white.opacity(0.08)
}

// MARK: - App Theme
struct AppTheme {
    static let cornerRadius: CGFloat = 20
    static let buttonCornerRadius: CGFloat = 16
    static let padding: CGFloat = 20
    static let smallPadding: CGFloat = 12
    static let cardSpacing: CGFloat = 16
    
    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.deepCharcoal,
                Color.deepCharcoal.opacity(0.95),
                Color(red: 0.15, green: 0.12, blue: 0.12)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var accentGradient: LinearGradient {
        LinearGradient(
            colors: [Color.emberOrange, Color.softGold],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var cardGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.white.opacity(0.12),
                Color.white.opacity(0.05)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Custom Button Styles
struct EmberButtonStyle: ButtonStyle {
    var isPrimary: Bool = true
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold, design: .rounded))
            .foregroundColor(isPrimary ? .deepCharcoal : .textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                Group {
                    if isPrimary {
                        AppTheme.accentGradient
                    } else {
                        Color.cardBackground
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius)
                    .stroke(isPrimary ? Color.clear : Color.white.opacity(0.1), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
    }
}

struct SmallButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .medium, design: .rounded))
            .foregroundColor(.textPrimary)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
    }
}

// MARK: - Card Modifier
struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(AppTheme.cardGradient)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardModifier())
    }
}

// MARK: - Progress Card
struct ProgressCard: View {
    @ObservedObject var gameData: GameDataManager
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                ProgressItem(
                    icon: "rhombus.fill",
                    value: "\(gameData.statistics.progressShards)",
                    label: "Shards",
                    color: .softGold
                )
                
                Divider()
                    .frame(height: 40)
                    .background(Color.white.opacity(0.2))
                
                ProgressItem(
                    icon: "flame.fill",
                    value: "\(gameData.statistics.emberMarks)",
                    label: "Marks",
                    color: .emberOrange
                )
                
                Divider()
                    .frame(height: 40)
                    .background(Color.white.opacity(0.2))
                
                ProgressItem(
                    icon: "star.fill",
                    value: "\(gameData.statistics.unlockedBadges.count)",
                    label: "Badges",
                    color: .white
                )
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Overall Progress")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.textSecondary)
                    
                    Spacer()
                    
                    Text("\(gameData.statistics.totalCompletedLevels) / \(totalLevels)")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(.textPrimary)
                }
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AppTheme.accentGradient)
                            .frame(width: progressWidth(in: geo.size.width), height: 8)
                    }
                }
                .frame(height: 8)
            }
        }
        .padding(AppTheme.padding)
        .cardStyle()
    }
    
    private var totalLevels: Int {
        (GameType.stepControl.totalLevels + GameType.heatBalance.totalLevels) * 3
    }
    
    private func progressWidth(in totalWidth: CGFloat) -> CGFloat {
        guard totalLevels > 0 else { return 0 }
        let progress = CGFloat(gameData.statistics.totalCompletedLevels) / CGFloat(totalLevels)
        return max(0, min(totalWidth, totalWidth * progress))
    }
}

struct ProgressItem: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)
            
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Daily Stats Card
struct DailyStatsCard: View {
    @ObservedObject var gameData: GameDataManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Session Summary")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(.textPrimary)
            
            HStack(spacing: 0) {
                StatItem(label: "Games", value: "\(gameData.statistics.totalGamesPlayed)")
                StatItem(label: "Streak", value: "\(gameData.statistics.bestStreak)")
                StatItem(label: "Accuracy", value: String(format: "%.0f%%", gameData.statistics.accuracyPercentage))
            }
        }
        .padding(AppTheme.padding)
        .cardStyle()
    }
}

struct StatItem: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.emberOrange)
            
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}
