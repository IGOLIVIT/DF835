//
//  StepControlGame.swift
//  DF835
//

import SwiftUI

struct StepControlGame: View {
    let level: Int
    let difficulty: Difficulty
    @ObservedObject var gameData: GameDataManager
    @Binding var showLevelComplete: Bool
    @Binding var levelResult: LevelResult?
    @Environment(\.dismiss) private var dismiss
    
    // Game state
    @State private var indicatorPosition: CGFloat = 0
    @State private var isPlaying = false
    @State private var currentSegment = 0
    @State private var hits = 0
    @State private var misses = 0
    @State private var streak = 0
    @State private var maxStreak = 0
    @State private var showFeedback = false
    @State private var feedbackIsHit = false
    @State private var gameEnded = false
    @State private var gameTimer: Timer?
    
    // Difficulty-based parameters
    private var speed: Double {
        let baseSpeed: Double = 0.2 // Slower base speed
        let difficultyMultiplier: Double
        switch difficulty {
        case .easy: difficultyMultiplier = 0.8
        case .medium: difficultyMultiplier = 1.2
        case .hard: difficultyMultiplier = 1.6
        }
        let levelMultiplier = 1.0 + Double(level - 1) * 0.02 // Smaller level increase
        return baseSpeed * difficultyMultiplier * levelMultiplier
    }
    
    private var safeZoneWidth: CGFloat {
        switch difficulty {
        case .easy: return 0.55 // Much wider safe zones
        case .medium: return 0.40
        case .hard: return 0.28
        }
    }
    
    private var totalSegments: Int {
        3 + min(level, 5) // Fewer segments
    }
    
    private var segments: [PathSegment] {
        var segs: [PathSegment] = []
        let segmentWidth = 1.0 / CGFloat(totalSegments)
        
        for i in 0..<totalSegments {
            let start = CGFloat(i) * segmentWidth
            let safeStart = start + segmentWidth * (0.5 - safeZoneWidth / 2)
            let safeEnd = safeStart + segmentWidth * safeZoneWidth
            
            segs.append(PathSegment(
                start: start,
                end: start + segmentWidth,
                safeStart: safeStart,
                safeEnd: safeEnd
            ))
        }
        return segs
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
                
                // Stats bar
                HStack(spacing: 30) {
                    GameStat(label: "Hits", value: "\(hits)", color: .softGold)
                    GameStat(label: "Streak", value: "\(streak)", color: .emberOrange)
                    GameStat(label: "Left", value: "\(max(0, totalSegments - currentSegment))", color: .textSecondary)
                }
                .padding(.bottom, 30)
                
                // Game area
                GeometryReader { geo in
                    ZStack {
                        // Path track
                        PathTrack(
                            segments: segments,
                            currentSegment: currentSegment,
                            width: geo.size.width - 40,
                            safeZoneWidth: safeZoneWidth
                        )
                        .frame(height: 60)
                        
                        // Moving indicator
                        PathIndicator(position: indicatorPosition, width: geo.size.width - 40)
                            .frame(height: 60)
                        
                        // Feedback overlay
                        if showFeedback {
                            FeedbackOverlay(isHit: feedbackIsHit)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(height: 150)
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Tap button
                Button {
                    handleTap()
                } label: {
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [Color.emberOrange, Color.emberOrange.opacity(0.7)],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 80
                                )
                            )
                            .frame(width: 120, height: 120)
                        
                        Text("TAP")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.deepCharcoal)
                    }
                }
                .disabled(!isPlaying)
                .opacity(isPlaying ? 1 : 0.5)
                .padding(.bottom, 40)
                
                // Start/Status
                if !isPlaying && currentSegment == 0 && !gameEnded {
                    Button("Start") {
                        startGame()
                    }
                    .buttonStyle(EmberButtonStyle())
                    .padding(.horizontal, AppTheme.padding)
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarHidden(true)
        .onDisappear {
            stopGame()
        }
    }
    
    private func startGame() {
        isPlaying = true
        gameEnded = false
        indicatorPosition = 0
        currentSegment = 0
        hits = 0
        misses = 0
        streak = 0
        maxStreak = 0
        
        startIndicatorMovement()
    }
    
    private func stopGame() {
        isPlaying = false
        gameTimer?.invalidate()
        gameTimer = nil
    }
    
    private func startIndicatorMovement() {
        gameTimer?.invalidate()
        
        let increment = CGFloat(speed) * 0.016
        let totalSegs = totalSegments
        
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { [self] timer in
            guard isPlaying else {
                timer.invalidate()
                return
            }
            
            indicatorPosition += increment
            
            if indicatorPosition >= 1.0 {
                indicatorPosition = 1.0
                timer.invalidate()
                gameTimer = nil
                isPlaying = false
                endGame()
                return
            }
            
            // Check if we passed a segment without tapping
            let newSegment = Int(indicatorPosition * CGFloat(totalSegs))
            if newSegment > currentSegment && newSegment <= totalSegs {
                if currentSegment < totalSegs {
                    misses += 1
                    streak = 0
                    currentSegment = newSegment
                }
            }
        }
    }
    
    private func handleTap() {
        guard isPlaying else { return }
        
        let currentPos = indicatorPosition
        let segmentIndex = min(Int(currentPos * CGFloat(totalSegments)), totalSegments - 1)
        
        guard segmentIndex < segments.count else { return }
        
        let segment = segments[segmentIndex]
        let isInSafeZone = currentPos >= segment.safeStart && currentPos <= segment.safeEnd
        
        showFeedback = true
        feedbackIsHit = isInSafeZone
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            showFeedback = false
        }
        
        if isInSafeZone {
            hits += 1
            streak += 1
            maxStreak = max(maxStreak, streak)
        } else {
            misses += 1
            streak = 0
        }
        
        currentSegment = segmentIndex + 1
        
        // Skip to next segment
        if currentSegment < totalSegments {
            indicatorPosition = CGFloat(currentSegment) / CGFloat(totalSegments)
        } else {
            stopGame()
            endGame()
        }
    }
    
    private func endGame() {
        guard !gameEnded else { return }
        gameEnded = true
        
        let accuracy = Double(hits) / Double(totalSegments)
        let passed = accuracy >= 0.5
        
        if passed {
            gameData.completeLevel(
                gameType: .stepControl,
                difficulty: difficulty,
                level: level,
                hits: hits,
                attempts: totalSegments,
                streak: maxStreak
            )
        }
        
        levelResult = LevelResult(
            passed: passed,
            hits: hits,
            total: totalSegments,
            streak: maxStreak,
            shardsEarned: passed ? (accuracy >= 0.9 ? 3 : (accuracy >= 0.7 ? 2 : 1)) : 0
        )
        showLevelComplete = true
    }
}

// MARK: - Path Segment
struct PathSegment {
    let start: CGFloat
    let end: CGFloat
    let safeStart: CGFloat
    let safeEnd: CGFloat
}

// MARK: - Path Track
struct PathTrack: View {
    let segments: [PathSegment]
    let currentSegment: Int
    let width: CGFloat
    let safeZoneWidth: CGFloat
    
    var body: some View {
        ZStack(alignment: .leading) {
            // Base track
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white.opacity(0.1))
                .frame(width: width, height: 20)
            
            // Safe zones
            ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                let zoneWidth = (segment.safeEnd - segment.safeStart) * width
                let zoneX = segment.safeStart * width
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(index < currentSegment ? Color.softGold.opacity(0.3) : Color.softGold.opacity(0.6))
                    .frame(width: max(4, zoneWidth), height: 16)
                    .offset(x: zoneX)
            }
            
            // Segment dividers
            ForEach(1..<segments.count, id: \.self) { i in
                Rectangle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 2, height: 20)
                    .offset(x: CGFloat(i) * width / CGFloat(segments.count) - 1)
            }
        }
        .frame(width: width)
    }
}

// MARK: - Path Indicator
struct PathIndicator: View {
    let position: CGFloat
    let width: CGFloat
    
    var body: some View {
        ZStack {
            // Glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.emberOrange.opacity(0.6), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 25
                    )
                )
                .frame(width: 50, height: 50)
            
            // Indicator
            Circle()
                .fill(Color.emberOrange)
                .frame(width: 20, height: 20)
        }
        .offset(x: position * width - width / 2)
    }
}

// MARK: - Feedback Overlay
struct FeedbackOverlay: View {
    let isHit: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(isHit ? Color.softGold.opacity(0.3) : Color.red.opacity(0.3))
                .frame(width: 100, height: 100)
            
            Image(systemName: isHit ? "checkmark" : "xmark")
                .font(.system(size: 40, weight: .bold))
                .foregroundColor(isHit ? .softGold : .red)
        }
    }
}

// MARK: - Game Header
struct GameHeader: View {
    let title: String
    let subtitle: String
    let onBack: () -> Void
    
    var body: some View {
        HStack {
            Button {
                onBack()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.textPrimary)
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(.textPrimary)
                
                Text(subtitle)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, AppTheme.padding)
    }
}

// MARK: - Game Stat
struct GameStat: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(color)
            
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.textSecondary)
        }
    }
}
