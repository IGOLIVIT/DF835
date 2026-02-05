//
//  OnboardingView.swift
//  DF835
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var gameData: GameDataManager
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            Color.deepCharcoal.ignoresSafeArea()
            
            VStack {
                Spacer()
                
                // Content
                TabView(selection: $currentPage) {
                    OnboardingPage(text: "Every step matters.")
                        .tag(0)
                    
                    OnboardingPage(text: "Control timing. Control risk.")
                        .tag(1)
                    
                    OnboardingPage(text: "Progress is earned, not given.")
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 200)
                
                Spacer()
                
                // Page indicators
                HStack(spacing: 10) {
                    ForEach(0..<3, id: \.self) { index in
                        Capsule()
                            .fill(currentPage == index ? Color.emberOrange : Color.white.opacity(0.3))
                            .frame(width: currentPage == index ? 24 : 8, height: 8)
                    }
                }
                .padding(.bottom, 30)
                
                // Continue button
                Button(action: {
                    if currentPage < 2 {
                        currentPage += 1
                    } else {
                        gameData.hasSeenOnboarding = true
                    }
                }) {
                    Text(currentPage < 2 ? "Continue" : "Begin")
                }
                .buttonStyle(EmberButtonStyle())
                .padding(.horizontal, AppTheme.padding)
                .padding(.bottom, 50)
            }
        }
    }
}

struct OnboardingPage: View {
    let text: String
    
    var body: some View {
        VStack(spacing: 20) {
            Text(text)
                .font(.system(size: 28, weight: .medium, design: .rounded))
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}
