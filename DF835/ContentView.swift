//
//  ContentView.swift
//  DF835
//

import SwiftUI

struct ContentView: View {
    @StateObject private var gameData = GameDataManager()
    
    var body: some View {
        if !gameData.hasSeenOnboarding {
            OnboardingView(gameData: gameData)
        } else {
            MainNavigationView(gameData: gameData)
        }
    }
}

struct MainNavigationView: View {
    @ObservedObject var gameData: GameDataManager
    @State private var showStatistics = false
    @State private var showSettings = false
    
    var body: some View {
        NavigationView {
            HomeScreen(
                gameData: gameData,
                showStatistics: $showStatistics,
                showSettings: $showSettings
            )
        }
        .navigationViewStyle(.stack)
        .sheet(isPresented: $showStatistics) {
            StatisticsView(gameData: gameData)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(gameData: gameData)
        }
    }
}

// MARK: - Home Screen
struct HomeScreen: View {
    @ObservedObject var gameData: GameDataManager
    @Binding var showStatistics: Bool
    @Binding var showSettings: Bool
    
    var body: some View {
        ZStack {
            Color.deepCharcoal.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: AppTheme.cardSpacing) {
                    // Progress Card
                    ProgressCard(gameData: gameData)
                    
                    // Game Cards with NavigationLink
                    VStack(spacing: AppTheme.cardSpacing) {
                        ForEach(GameType.allCases, id: \.self) { game in
                            NavigationLink(destination: DifficultyScreen(gameType: game, gameData: gameData)) {
                                GameCardContent(gameType: game, gameData: gameData)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    
                    // Daily Stats
                    DailyStatsCard(gameData: gameData)
                    
                    // Action Buttons
                    VStack(spacing: 12) {
                        Button("Statistics") {
                            showStatistics = true
                        }
                        .buttonStyle(EmberButtonStyle(isPrimary: false))
                        
                        Button("Settings") {
                            showSettings = true
                        }
                        .buttonStyle(EmberButtonStyle(isPrimary: false))
                    }
                    .padding(.top, 8)
                }
                .padding(AppTheme.padding)
                .padding(.top, 10)
                .padding(.bottom, 30)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            gameData.startSession()
        }
    }
}

// MARK: - Difficulty Screen
struct DifficultyScreen: View {
    let gameType: GameType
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
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.textPrimary)
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    Text(gameType.rawValue)
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(.textPrimary)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, AppTheme.padding)
                .padding(.top, 10)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: AppTheme.cardSpacing) {
                        // Game info
                        VStack(spacing: 8) {
                            Image(systemName: gameType.icon)
                                .font(.system(size: 48))
                                .foregroundColor(.emberOrange)
                                .padding(.bottom, 8)
                            
                            Text(gameType.description)
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundColor(.textSecondary)
                            
                            Text("\(gameType.totalLevels) levels per difficulty")
                                .font(.system(size: 14, weight: .regular, design: .rounded))
                                .foregroundColor(.textSecondary.opacity(0.7))
                        }
                        .padding(.vertical, 20)
                        
                        // Difficulty cards
                        ForEach(Difficulty.allCases, id: \.self) { difficulty in
                            let isUnlocked = gameData.isDifficultyUnlocked(difficulty)
                            
                            if isUnlocked {
                                NavigationLink(destination: LevelScreen(gameType: gameType, difficulty: difficulty, gameData: gameData)) {
                                    DifficultyCardContent(
                                        difficulty: difficulty,
                                        gameType: gameType,
                                        gameData: gameData,
                                        isUnlocked: true
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            } else {
                                DifficultyCardContent(
                                    difficulty: difficulty,
                                    gameType: gameType,
                                    gameData: gameData,
                                    isUnlocked: false
                                )
                            }
                        }
                    }
                    .padding(AppTheme.padding)
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Level Screen
struct LevelScreen: View {
    let gameType: GameType
    let difficulty: Difficulty
    @ObservedObject var gameData: GameDataManager
    @Environment(\.dismiss) private var dismiss
    
    private var progress: LevelProgress {
        gameData.getProgress(for: gameType, difficulty: difficulty)
    }
    
    var body: some View {
        ZStack {
            Color.deepCharcoal.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.textPrimary)
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 2) {
                        Text(gameType.rawValue)
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundColor(.textPrimary)
                        
                        Text(difficulty.rawValue)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(difficulty.color)
                    }
                    
                    Spacer()
                    
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, AppTheme.padding)
                .padding(.top, 10)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Progress summary
                        HStack(spacing: 20) {
                            ProgressInfoItem(
                                label: "Completed",
                                value: "\(progress.completedLevels.count)",
                                total: "\(gameType.totalLevels)"
                            )
                            
                            ProgressInfoItem(
                                label: "Current",
                                value: "Level \(progress.currentLevel)",
                                total: nil
                            )
                        }
                        .padding(AppTheme.padding)
                        .cardStyle()
                        
                        // Level grid
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)
                        ], spacing: 12) {
                            ForEach(1...gameType.totalLevels, id: \.self) { level in
                                let isLocked = level > progress.currentLevel
                                let isCompleted = progress.completedLevels.contains(level)
                                
                                if !isLocked {
                                    NavigationLink(destination: GameScreen(gameType: gameType, difficulty: difficulty, level: level, gameData: gameData)) {
                                        LevelButtonContent(
                                            level: level,
                                            isCompleted: isCompleted,
                                            isLocked: false,
                                            difficulty: difficulty
                                        )
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                } else {
                                    LevelButtonContent(
                                        level: level,
                                        isCompleted: false,
                                        isLocked: true,
                                        difficulty: difficulty
                                    )
                                }
                            }
                        }
                    }
                    .padding(AppTheme.padding)
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Game Screen
struct GameScreen: View {
    let gameType: GameType
    let difficulty: Difficulty
    let level: Int
    @ObservedObject var gameData: GameDataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var showLevelComplete = false
    @State private var levelResult: LevelResult?
    @State private var gameId = UUID()
    
    var body: some View {
        ZStack {
            Group {
                switch gameType {
                case .stepControl:
                    StepControlGame(
                        level: level,
                        difficulty: difficulty,
                        gameData: gameData,
                        showLevelComplete: $showLevelComplete,
                        levelResult: $levelResult
                    )
                case .heatBalance:
                    HeatBalanceGame(
                        level: level,
                        difficulty: difficulty,
                        gameData: gameData,
                        showLevelComplete: $showLevelComplete,
                        levelResult: $levelResult
                    )
                }
            }
            .id(gameId)
            
            if showLevelComplete, let result = levelResult {
                LevelCompleteView(
                    result: result,
                    onContinue: {
                        showLevelComplete = false
                        levelResult = nil
                        dismiss()
                    },
                    onRetry: {
                        showLevelComplete = false
                        levelResult = nil
                        gameId = UUID()
                    }
                )
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Content Views

struct GameCardContent: View {
    let gameType: GameType
    @ObservedObject var gameData: GameDataManager
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.emberOrange.opacity(0.3), Color.emberOrange.opacity(0.1)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 30
                        )
                    )
                    .frame(width: 60, height: 60)
                
                Image(systemName: gameType.icon)
                    .font(.system(size: 24))
                    .foregroundColor(.emberOrange)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(gameType.rawValue)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.textPrimary)
                
                Text(gameType.description)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(.textSecondary)
                
                Text("\(completedLevels) levels completed")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.softGold)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.textSecondary)
        }
        .padding(AppTheme.padding)
        .cardStyle()
    }
    
    private var completedLevels: Int {
        switch gameType {
        case .stepControl:
            return gameData.statistics.stepControlLevelsCompleted.values.reduce(0, +)
        case .heatBalance:
            return gameData.statistics.heatBalanceLevelsCompleted.values.reduce(0, +)
        }
    }
}

struct DifficultyCardContent: View {
    let difficulty: Difficulty
    let gameType: GameType
    @ObservedObject var gameData: GameDataManager
    let isUnlocked: Bool
    
    private var progress: LevelProgress {
        gameData.getProgress(for: gameType, difficulty: difficulty)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                HStack(spacing: 6) {
                    Circle()
                        .fill(difficulty.color)
                        .frame(width: 12, height: 12)
                    
                    Text(difficulty.rawValue)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(.textPrimary)
                }
                
                Spacer()
                
                if !isUnlocked {
                    HStack(spacing: 4) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 12))
                        Text("\(difficulty.requiredShards) shards")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                    }
                    .foregroundColor(.textSecondary)
                } else {
                    HStack(spacing: 4) {
                        Text("\(progress.completedLevels.count)/\(gameType.totalLevels)")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.softGold)
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.textSecondary)
                    }
                }
            }
            
            if isUnlocked {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 6)
                        
                        RoundedRectangle(cornerRadius: 3)
                            .fill(difficulty.color)
                            .frame(width: progressWidth(in: geo.size.width), height: 6)
                    }
                }
                .frame(height: 6)
            }
        }
        .padding(AppTheme.padding)
        .cardStyle()
        .opacity(isUnlocked ? 1 : 0.6)
    }
    
    private func progressWidth(in totalWidth: CGFloat) -> CGFloat {
        guard gameType.totalLevels > 0 else { return 0 }
        let progressValue = CGFloat(progress.completedLevels.count) / CGFloat(gameType.totalLevels)
        return max(0, min(totalWidth, totalWidth * progressValue))
    }
}

struct LevelButtonContent: View {
    let level: Int
    let isCompleted: Bool
    let isLocked: Bool
    let difficulty: Difficulty
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(backgroundColor)
                .frame(height: 80)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(borderColor, lineWidth: isCompleted ? 2 : 1)
                )
            
            VStack(spacing: 4) {
                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.textSecondary.opacity(0.5))
                } else if isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(difficulty.color)
                }
                
                Text("\(level)")
                    .font(.system(size: isLocked ? 16 : 22, weight: .bold, design: .rounded))
                    .foregroundColor(isLocked ? .textSecondary.opacity(0.5) : .textPrimary)
            }
        }
    }
    
    private var backgroundColor: Color {
        if isCompleted {
            return difficulty.color.opacity(0.15)
        } else if isLocked {
            return Color.white.opacity(0.03)
        } else {
            return Color.white.opacity(0.08)
        }
    }
    
    private var borderColor: Color {
        if isCompleted {
            return difficulty.color.opacity(0.5)
        } else if isLocked {
            return Color.white.opacity(0.05)
        } else {
            return Color.white.opacity(0.15)
        }
    }
}

struct ProgressInfoItem: View {
    let label: String
    let value: String
    let total: String?
    
    var body: some View {
        VStack(spacing: 4) {
            if let total = total {
                HStack(spacing: 2) {
                    Text(value)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.emberOrange)
                    Text("/\(total)")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundColor(.textSecondary)
                }
            } else {
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.emberOrange)
            }
            
            Text(label)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ContentView()
}
