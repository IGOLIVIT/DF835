//
//  SettingsView.swift
//  DF835
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var gameData: GameDataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var showResetConfirmation = false
    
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
                    
                    Text("Settings")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(.textPrimary)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, AppTheme.padding)
                .padding(.top, 16)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: AppTheme.cardSpacing) {
                        // Stats summary
                        VStack(spacing: 16) {
                            SettingsStatRow(
                                icon: "gamecontroller.fill",
                                label: "Total Games Played",
                                value: "\(gameData.statistics.totalGamesPlayed)"
                            )
                            
                            Divider()
                                .background(Color.white.opacity(0.1))
                            
                            SettingsStatRow(
                                icon: "flame.fill",
                                label: "Best Streak",
                                value: "\(gameData.statistics.bestStreak)"
                            )
                            
                            Divider()
                                .background(Color.white.opacity(0.1))
                            
                            SettingsStatRow(
                                icon: "checkmark.circle.fill",
                                label: "Total Completed Levels",
                                value: "\(gameData.statistics.totalCompletedLevels)"
                            )
                        }
                        .padding(AppTheme.padding)
                        .cardStyle()
                        
                        // Reset button
                        Button {
                            showResetConfirmation = true
                        } label: {
                            HStack {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 18))
                                
                                Text("Reset Progress")
                                    .font(.system(size: 17, weight: .medium, design: .rounded))
                                
                                Spacer()
                            }
                            .foregroundColor(.red)
                            .padding(AppTheme.padding)
                            .cardStyle()
                        }
                    }
                    .padding(AppTheme.padding)
                    .padding(.bottom, 30)
                }
            }
        }
        .alert("Reset Progress", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                gameData.resetAllProgress()
                dismiss()
            }
        } message: {
            Text("Are you sure you want to reset all progress? This action cannot be undone.")
        }
    }
}

struct SettingsStatRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.emberOrange)
                .frame(width: 32)
            
            Text(label)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.softGold)
        }
    }
}
