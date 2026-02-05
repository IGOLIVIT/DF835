//
//  HeatBalanceGame.swift
//  DF835
//

import SwiftUI

struct HeatBalanceGame: View {
    let level: Int
    let difficulty: Difficulty
    @ObservedObject var gameData: GameDataManager
    @Binding var showLevelComplete: Bool
    @Binding var levelResult: LevelResult?
    @Environment(\.dismiss) private var dismiss
    
    // Game state
    @State private var fillLevel: CGFloat = 0
    @State private var isPlaying = false
    @State private var currentRound = 0
    @State private var hits = 0
    @State private var overheats = 0
    @State private var roundScores: [Int] = []
    @State private var showWarning = false
    @State private var showRoundResult = false
    @State private var lastRoundScore = 0
    @State private var lastRoundWasOverheat = false
    @State private var gameEnded = false
    @State private var gameTimer: Timer?
    
    private let totalRounds = 5
    
    // Difficulty-based parameters
    private var fillSpeed: CGFloat {
        let baseSpeed: CGFloat = 0.25
        let difficultyMultiplier: CGFloat
        switch difficulty {
        case .easy: difficultyMultiplier = 1.0
        case .medium: difficultyMultiplier = 1.5
        case .hard: difficultyMultiplier = 2.2
        }
        let levelMultiplier = 1.0 + CGFloat(level - 1) * 0.06
        return baseSpeed * difficultyMultiplier * levelMultiplier
    }
    
    private var warningThreshold: CGFloat {
        switch difficulty {
        case .easy: return 0.70
        case .medium: return 0.78
        case .hard: return 0.88
        }
    }
    
    private var optimalZone: ClosedRange<CGFloat> {
        0.72...0.90
    }
    
    var body: some View {
        ZStack {
            Color.deepCharcoal.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                GameHeader(
                    title: "Level \(level)",
                    subtitle: difficulty.rawValue,
                    onBack: {
                        stopGame()
                        dismiss()
                    }
                )
                .padding(.top, 8)
                
                Spacer()
                
                // Stats
                HStack(spacing: 30) {
                    GameStat(label: "Round", value: "\(min(currentRound + 1, totalRounds))/\(totalRounds)", color: .textPrimary)
                    GameStat(label: "Score", value: "\(totalScore)", color: .softGold)
                    GameStat(label: "Perfect", value: "\(hits)", color: .emberOrange)
                }
                .padding(.bottom, 30)
                
                // Energy meter
                HStack(spacing: 30) {
                    // Meter
                    EnergyMeter(
                        fillLevel: fillLevel,
                        warningThreshold: warningThreshold,
                        optimalZone: optimalZone,
                        showWarning: showWarning
                    )
                    .frame(width: 80, height: 300)
                    
                    // Instructions / feedback
                    VStack(spacing: 16) {
                        if showRoundResult {
                            RoundResultView(score: lastRoundScore, isOverheat: lastRoundWasOverheat)
                        } else if isPlaying {
                            VStack(spacing: 8) {
                                Text("Stop before")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.textSecondary)
                                
                                Text("OVERHEAT")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundColor(showWarning ? .red : .emberOrange)
                                
                                if showWarning {
                                    Text("WARNING")
                                        .font(.system(size: 14, weight: .bold, design: .rounded))
                                        .foregroundColor(.red)
                                }
                            }
                        } else {
                            VStack(spacing: 8) {
                                Text("Fill the meter")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.textSecondary)
                                
                                Text("Higher = More points")
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundColor(.textSecondary.opacity(0.7))
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 40)
                
                Spacer()
                
                // Action button
                if isPlaying {
                    Button {
                        stopFilling()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.emberOrange, Color.softGold],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(height: 70)
                            
                            Text("STOP")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.deepCharcoal)
                        }
                    }
                    .padding(.horizontal, AppTheme.padding)
                    .padding(.bottom, 40)
                } else if currentRound < totalRounds && !showRoundResult && !gameEnded {
                    Button(currentRound == 0 ? "Start" : "Next Round") {
                        startRound()
                    }
                    .buttonStyle(EmberButtonStyle())
                    .padding(.horizontal, AppTheme.padding)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
        .onDisappear {
            stopGame()
        }
    }
    
    private var totalScore: Int {
        roundScores.reduce(0, +)
    }
    
    private func startRound() {
        fillLevel = 0
        showWarning = false
        showRoundResult = false
        lastRoundWasOverheat = false
        isPlaying = true
        
        let speed = fillSpeed
        let threshold = warningThreshold
        
        gameTimer?.invalidate()
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { [self] timer in
            guard isPlaying else {
                timer.invalidate()
                return
            }
            
            let increment = speed * 0.016
            fillLevel += increment
            
            // Check warning
            if fillLevel >= threshold && !showWarning {
                showWarning = true
            }
            
            // Check overheat
            if fillLevel >= 1.0 {
                fillLevel = 1.0
                timer.invalidate()
                gameTimer = nil
                handleOverheat()
            }
        }
    }
    
    private func stopFilling() {
        guard isPlaying else { return }
        
        gameTimer?.invalidate()
        gameTimer = nil
        isPlaying = false
        
        // Calculate score
        let score = calculateScore(for: fillLevel)
        lastRoundScore = score
        lastRoundWasOverheat = false
        roundScores.append(score)
        
        if optimalZone.contains(fillLevel) {
            hits += 1
        }
        
        showRoundResult = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            showRoundResult = false
            currentRound += 1
            
            if currentRound >= totalRounds {
                endGame()
            }
        }
    }
    
    private func handleOverheat() {
        isPlaying = false
        overheats += 1
        lastRoundScore = 0
        lastRoundWasOverheat = true
        roundScores.append(0)
        
        showRoundResult = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            showRoundResult = false
            currentRound += 1
            fillLevel = 0
            showWarning = false
            
            if currentRound >= totalRounds {
                endGame()
            }
        }
    }
    
    private func calculateScore(for level: CGFloat) -> Int {
        if level >= 1.0 {
            return 0 // Overheat
        }
        
        // Base score from fill level
        let baseScore = Int(level * 100)
        
        // Bonus for optimal zone
        if optimalZone.contains(level) {
            return baseScore + 50
        }
        
        return baseScore
    }
    
    private func stopGame() {
        isPlaying = false
        gameTimer?.invalidate()
        gameTimer = nil
    }
    
    private func endGame() {
        guard !gameEnded else { return }
        gameEnded = true
        stopGame()
        
        let avgScore = totalRounds > 0 ? totalScore / totalRounds : 0
        let passed = avgScore >= 50 && overheats < totalRounds
        
        if passed {
            gameData.completeLevel(
                gameType: .heatBalance,
                difficulty: difficulty,
                level: level,
                hits: hits,
                attempts: totalRounds,
                streak: hits
            )
        }
        
        levelResult = LevelResult(
            passed: passed,
            hits: hits,
            total: totalRounds,
            streak: hits,
            shardsEarned: passed ? (hits >= totalRounds - 1 ? 3 : (hits >= totalRounds / 2 ? 2 : 1)) : 0
        )
        showLevelComplete = true
    }
}

// MARK: - Energy Meter
struct EnergyMeter: View {
    let fillLevel: CGFloat
    let warningThreshold: CGFloat
    let optimalZone: ClosedRange<CGFloat>
    let showWarning: Bool
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                // Background
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.1))
                
                // Optimal zone indicator
                VStack(spacing: 0) {
                    Spacer()
                        .frame(height: geo.size.height * (1 - optimalZone.upperBound))
                    
                    Rectangle()
                        .fill(Color.softGold.opacity(0.2))
                        .frame(height: geo.size.height * (optimalZone.upperBound - optimalZone.lowerBound))
                    
                    Spacer()
                        .frame(height: geo.size.height * optimalZone.lowerBound)
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
                // Fill
                RoundedRectangle(cornerRadius: 14)
                    .fill(fillGradient)
                    .frame(height: max(0, geo.size.height * fillLevel - 4))
                    .padding(2)
                
                // Border
                RoundedRectangle(cornerRadius: 16)
                    .stroke(showWarning ? Color.red.opacity(0.8) : Color.white.opacity(0.2), lineWidth: 2)
                
                // Zone markers
                VStack(spacing: 0) {
                    // Danger zone line
                    Spacer()
                    
                    HStack {
                        Rectangle()
                            .fill(Color.red.opacity(0.6))
                            .frame(width: 20, height: 2)
                        Spacer()
                    }
                    
                    Spacer()
                        .frame(height: geo.size.height * warningThreshold)
                }
            }
        }
    }
    
    private var fillGradient: LinearGradient {
        let colors: [Color]
        if fillLevel >= 0.95 {
            colors = [.red, .orange]
        } else if fillLevel >= warningThreshold {
            colors = [.orange, .emberOrange]
        } else {
            colors = [.emberOrange, .softGold]
        }
        
        return LinearGradient(colors: colors, startPoint: .bottom, endPoint: .top)
    }
}

// MARK: - Round Result View
struct RoundResultView: View {
    let score: Int
    let isOverheat: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            if isOverheat {
                Image(systemName: "flame.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.red)
                
                Text("OVERHEAT!")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.red)
            } else {
                Text("+\(score)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.softGold)
                
                if score >= 100 {
                    Text("PERFECT!")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.emberOrange)
                } else if score >= 75 {
                    Text("Great!")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.softGold)
                }
            }
        }
    }
}
