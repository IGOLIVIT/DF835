//
//  StatisticsView.swift
//  DF835
//

import SwiftUI

struct StatisticsView: View {
    @ObservedObject var gameData: GameDataManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.deepCharcoal.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.textPrimary)
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Text("Statistics")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(.textPrimary)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, AppTheme.padding)
                .padding(.top, 16)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: AppTheme.cardSpacing) {
                        // Overview stats
                        VStack(spacing: 20) {
                            Text("Overview")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(.textPrimary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 16),
                                GridItem(.flexible(), spacing: 16)
                            ], spacing: 16) {
                                StatCard(
                                    icon: "play.circle.fill",
                                    label: "Total Sessions",
                                    value: "\(gameData.statistics.totalSessions)",
                                    color: .emberOrange
                                )
                                
                                StatCard(
                                    icon: "target",
                                    label: "Accuracy",
                                    value: String(format: "%.1f%%", gameData.statistics.accuracyPercentage),
                                    color: .softGold
                                )
                                
                                StatCard(
                                    icon: "checkmark.circle.fill",
                                    label: "Levels Done",
                                    value: "\(gameData.statistics.totalCompletedLevels)",
                                    color: .green
                                )
                                
                                StatCard(
                                    icon: "star.fill",
                                    label: "Best Difficulty",
                                    value: gameData.statistics.bestDifficultyReached.rawValue,
                                    color: gameData.statistics.bestDifficultyReached.color
                                )
                            }
                        }
                        .padding(AppTheme.padding)
                        .cardStyle()
                        
                        // Game-specific stats
                        VStack(spacing: 20) {
                            Text("Step Control")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(.textPrimary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            GameProgressBars(
                                easyCompleted: gameData.statistics.stepControlLevelsCompleted[.easy] ?? 0,
                                mediumCompleted: gameData.statistics.stepControlLevelsCompleted[.medium] ?? 0,
                                hardCompleted: gameData.statistics.stepControlLevelsCompleted[.hard] ?? 0,
                                totalLevels: GameType.stepControl.totalLevels
                            )
                        }
                        .padding(AppTheme.padding)
                        .cardStyle()
                        
                        VStack(spacing: 20) {
                            Text("Heat Balance")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundColor(.textPrimary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            GameProgressBars(
                                easyCompleted: gameData.statistics.heatBalanceLevelsCompleted[.easy] ?? 0,
                                mediumCompleted: gameData.statistics.heatBalanceLevelsCompleted[.medium] ?? 0,
                                hardCompleted: gameData.statistics.heatBalanceLevelsCompleted[.hard] ?? 0,
                                totalLevels: GameType.heatBalance.totalLevels
                            )
                        }
                        .padding(AppTheme.padding)
                        .cardStyle()
                        
                        // Badges
                        if !gameData.statistics.unlockedBadges.isEmpty {
                            VStack(spacing: 16) {
                                Text("Badges")
                                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                                    .foregroundColor(.textPrimary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                
                                LazyVGrid(columns: [
                                    GridItem(.flexible()),
                                    GridItem(.flexible()),
                                    GridItem(.flexible())
                                ], spacing: 12) {
                                    ForEach(gameData.statistics.unlockedBadges, id: \.self) { badge in
                                        BadgeView(badge: badge)
                                    }
                                }
                            }
                            .padding(AppTheme.padding)
                            .cardStyle()
                        }
                    }
                    .padding(AppTheme.padding)
                    .padding(.bottom, 30)
                }
            }
        }
    }
}

struct StatCard: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct GameProgressBars: View {
    let easyCompleted: Int
    let mediumCompleted: Int
    let hardCompleted: Int
    let totalLevels: Int
    
    var body: some View {
        VStack(spacing: 12) {
            DifficultyProgressBar(
                difficulty: .easy,
                completed: easyCompleted,
                total: totalLevels
            )
            
            DifficultyProgressBar(
                difficulty: .medium,
                completed: mediumCompleted,
                total: totalLevels
            )
            
            DifficultyProgressBar(
                difficulty: .hard,
                completed: hardCompleted,
                total: totalLevels
            )
        }
    }
}

struct DifficultyProgressBar: View {
    let difficulty: Difficulty
    let completed: Int
    let total: Int
    
    var body: some View {
        VStack(spacing: 6) {
            HStack {
                HStack(spacing: 6) {
                    Circle()
                        .fill(difficulty.color)
                        .frame(width: 8, height: 8)
                    
                    Text(difficulty.rawValue)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.textPrimary)
                }
                
                Spacer()
                
                Text("\(completed)/\(total)")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(.textSecondary)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(difficulty.color)
                        .frame(width: progressWidth(in: geo.size.width), height: 8)
                }
            }
            .frame(height: 8)
        }
    }
    
    private func progressWidth(in totalWidth: CGFloat) -> CGFloat {
        guard total > 0 else { return 0 }
        let progress = CGFloat(completed) / CGFloat(total)
        return max(0, min(totalWidth, totalWidth * progress))
    }
}

struct BadgeView: View {
    let badge: String
    
    private var badgeInfo: (icon: String, name: String, color: Color) {
        switch badge {
        case "first_step":
            return ("figure.walk", "First Step", .softGold)
        case "path_walker":
            return ("figure.run", "Path Walker", .emberOrange)
        case "precision_master":
            return ("target", "Precision", .green)
        case "streak_holder":
            return ("flame.fill", "Streak", .red)
        default:
            return ("star.fill", "Badge", .white)
        }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(badgeInfo.color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: badgeInfo.icon)
                    .font(.system(size: 22))
                    .foregroundColor(badgeInfo.color)
            }
            
            Text(badgeInfo.name)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(.textSecondary)
                .lineLimit(1)
        }
    }
}
