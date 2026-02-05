//
//  GameDataManager.swift
//  DF835
//

import SwiftUI
import Combine

// MARK: - Game Types
enum GameType: String, Codable, CaseIterable {
    case stepControl = "Step Control"
    case heatBalance = "Heat Balance"
    
    var icon: String {
        switch self {
        case .stepControl: return "figure.walk"
        case .heatBalance: return "flame.fill"
        }
    }
    
    var description: String {
        switch self {
        case .stepControl: return "Timing & precision"
        case .heatBalance: return "Risk & control"
        }
    }
    
    var totalLevels: Int {
        switch self {
        case .stepControl: return 15
        case .heatBalance: return 12
        }
    }
}

enum Difficulty: String, Codable, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var color: Color {
        switch self {
        case .easy: return .green
        case .medium: return .softGold
        case .hard: return .emberOrange
        }
    }
    
    var requiredShards: Int {
        switch self {
        case .easy: return 0
        case .medium: return 10
        case .hard: return 30
        }
    }
}

// MARK: - Game Statistics
struct GameStatistics: Codable {
    var totalGamesPlayed: Int = 0
    var totalSessions: Int = 0
    var bestStreak: Int = 0
    var totalHits: Int = 0
    var totalAttempts: Int = 0
    var stepControlLevelsCompleted: [Difficulty: Int] = [.easy: 0, .medium: 0, .hard: 0]
    var heatBalanceLevelsCompleted: [Difficulty: Int] = [.easy: 0, .medium: 0, .hard: 0]
    var progressShards: Int = 0
    var emberMarks: Int = 0
    var unlockedBadges: [String] = []
    
    var accuracyPercentage: Double {
        guard totalAttempts > 0 else { return 0 }
        return (Double(totalHits) / Double(totalAttempts)) * 100
    }
    
    var totalCompletedLevels: Int {
        let stepTotal = stepControlLevelsCompleted.values.reduce(0, +)
        let heatTotal = heatBalanceLevelsCompleted.values.reduce(0, +)
        return stepTotal + heatTotal
    }
    
    var bestDifficultyReached: Difficulty {
        if heatBalanceLevelsCompleted[.hard, default: 0] > 0 || stepControlLevelsCompleted[.hard, default: 0] > 0 {
            return .hard
        } else if heatBalanceLevelsCompleted[.medium, default: 0] > 0 || stepControlLevelsCompleted[.medium, default: 0] > 0 {
            return .medium
        }
        return .easy
    }
}

// MARK: - Level Progress
struct LevelProgress: Codable {
    var gameType: GameType
    var difficulty: Difficulty
    var currentLevel: Int = 1
    var completedLevels: Set<Int> = []
    var bestScores: [Int: Int] = [:]
}

// MARK: - Game Data Manager
class GameDataManager: ObservableObject {
    @Published var hasSeenOnboarding: Bool {
        didSet { save() }
    }
    
    @Published var statistics: GameStatistics {
        didSet { save() }
    }
    
    @Published var stepControlProgress: [Difficulty: LevelProgress] {
        didSet { save() }
    }
    
    @Published var heatBalanceProgress: [Difficulty: LevelProgress] {
        didSet { save() }
    }
    
    private let userDefaultsKey = "EmberPathGameData"
    private var hasStartedSession = false
    
    init() {
        // Load saved data or initialize defaults
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let savedData = try? JSONDecoder().decode(SavedGameData.self, from: data) {
            self.hasSeenOnboarding = savedData.hasSeenOnboarding
            self.statistics = savedData.statistics
            self.stepControlProgress = savedData.stepControlProgress
            self.heatBalanceProgress = savedData.heatBalanceProgress
        } else {
            self.hasSeenOnboarding = false
            self.statistics = GameStatistics()
            self.stepControlProgress = [
                .easy: LevelProgress(gameType: .stepControl, difficulty: .easy),
                .medium: LevelProgress(gameType: .stepControl, difficulty: .medium),
                .hard: LevelProgress(gameType: .stepControl, difficulty: .hard)
            ]
            self.heatBalanceProgress = [
                .easy: LevelProgress(gameType: .heatBalance, difficulty: .easy),
                .medium: LevelProgress(gameType: .heatBalance, difficulty: .medium),
                .hard: LevelProgress(gameType: .heatBalance, difficulty: .hard)
            ]
        }
    }
    
    private func save() {
        let savedData = SavedGameData(
            hasSeenOnboarding: hasSeenOnboarding,
            statistics: statistics,
            stepControlProgress: stepControlProgress,
            heatBalanceProgress: heatBalanceProgress
        )
        if let data = try? JSONEncoder().encode(savedData) {
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        }
    }
    
    func completeLevel(gameType: GameType, difficulty: Difficulty, level: Int, hits: Int, attempts: Int, streak: Int) {
        statistics.totalGamesPlayed += 1
        statistics.totalHits += hits
        statistics.totalAttempts += attempts
        if streak > statistics.bestStreak {
            statistics.bestStreak = streak
        }
        
        // Award shards based on performance
        let accuracy = attempts > 0 ? Double(hits) / Double(attempts) : 0
        var shardsEarned = 1
        if accuracy >= 0.9 { shardsEarned = 3 }
        else if accuracy >= 0.7 { shardsEarned = 2 }
        statistics.progressShards += shardsEarned
        
        // Award ember marks for perfect levels
        if accuracy == 1.0 {
            statistics.emberMarks += 1
        }
        
        // Update level progress
        switch gameType {
        case .stepControl:
            stepControlProgress[difficulty]?.completedLevels.insert(level)
            let completedCount = stepControlProgress[difficulty]?.completedLevels.count ?? 0
            statistics.stepControlLevelsCompleted[difficulty] = completedCount
            if level < gameType.totalLevels {
                stepControlProgress[difficulty]?.currentLevel = max(stepControlProgress[difficulty]?.currentLevel ?? 1, level + 1)
            }
        case .heatBalance:
            heatBalanceProgress[difficulty]?.completedLevels.insert(level)
            let completedCount = heatBalanceProgress[difficulty]?.completedLevels.count ?? 0
            statistics.heatBalanceLevelsCompleted[difficulty] = completedCount
            if level < gameType.totalLevels {
                heatBalanceProgress[difficulty]?.currentLevel = max(heatBalanceProgress[difficulty]?.currentLevel ?? 1, level + 1)
            }
        }
        
        // Check for badges
        checkAndAwardBadges()
    }
    
    func startSession() {
        guard !hasStartedSession else { return }
        hasStartedSession = true
        statistics.totalSessions += 1
    }
    
    func isDifficultyUnlocked(_ difficulty: Difficulty) -> Bool {
        return statistics.progressShards >= difficulty.requiredShards
    }
    
    func getProgress(for gameType: GameType, difficulty: Difficulty) -> LevelProgress {
        switch gameType {
        case .stepControl:
            return stepControlProgress[difficulty] ?? LevelProgress(gameType: gameType, difficulty: difficulty)
        case .heatBalance:
            return heatBalanceProgress[difficulty] ?? LevelProgress(gameType: gameType, difficulty: difficulty)
        }
    }
    
    func resetAllProgress() {
        hasSeenOnboarding = false
        hasStartedSession = false
        statistics = GameStatistics()
        stepControlProgress = [
            .easy: LevelProgress(gameType: .stepControl, difficulty: .easy),
            .medium: LevelProgress(gameType: .stepControl, difficulty: .medium),
            .hard: LevelProgress(gameType: .stepControl, difficulty: .hard)
        ]
        heatBalanceProgress = [
            .easy: LevelProgress(gameType: .heatBalance, difficulty: .easy),
            .medium: LevelProgress(gameType: .heatBalance, difficulty: .medium),
            .hard: LevelProgress(gameType: .heatBalance, difficulty: .hard)
        ]
    }
    
    private func checkAndAwardBadges() {
        // First level badge
        if statistics.totalCompletedLevels >= 1 && !statistics.unlockedBadges.contains("first_step") {
            statistics.unlockedBadges.append("first_step")
        }
        
        // 10 levels badge
        if statistics.totalCompletedLevels >= 10 && !statistics.unlockedBadges.contains("path_walker") {
            statistics.unlockedBadges.append("path_walker")
        }
        
        // Perfect accuracy badge
        if statistics.emberMarks >= 5 && !statistics.unlockedBadges.contains("precision_master") {
            statistics.unlockedBadges.append("precision_master")
        }
        
        // Streak badge
        if statistics.bestStreak >= 10 && !statistics.unlockedBadges.contains("streak_holder") {
            statistics.unlockedBadges.append("streak_holder")
        }
    }
}

// MARK: - Saved Data Structure
struct SavedGameData: Codable {
    var hasSeenOnboarding: Bool
    var statistics: GameStatistics
    var stepControlProgress: [Difficulty: LevelProgress]
    var heatBalanceProgress: [Difficulty: LevelProgress]
}

// MARK: - Codable Extensions for Difficulty Dictionary
extension Difficulty: CodingKey {
    var stringValue: String { rawValue }
    var intValue: Int? { nil }
    
    init?(stringValue: String) {
        self.init(rawValue: stringValue)
    }
    
    init?(intValue: Int) {
        return nil
    }
}

extension KeyedDecodingContainer where K == Difficulty {
    func decode(_ type: Int.Type, forKey key: Difficulty) throws -> Int {
        try decodeIfPresent(type, forKey: key) ?? 0
    }
}
