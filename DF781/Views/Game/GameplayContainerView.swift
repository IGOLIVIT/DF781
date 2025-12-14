//
//  GameplayContainerView.swift
//  DF781
//

import SwiftUI

struct GameplayContainerView: View {
    let game: GameType
    let difficulty: Difficulty
    let startingLevel: Int
    @ObservedObject var progressManager: GameProgressManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var currentLevel: Int
    @State private var showLevelComplete = false
    @State private var showGameComplete = false
    @State private var levelScore = 0
    @State private var levelTime: TimeInterval = 0
    @State private var sessionStartTime = Date()
    
    init(game: GameType, difficulty: Difficulty, startingLevel: Int, progressManager: GameProgressManager) {
        self.game = game
        self.difficulty = difficulty
        self.startingLevel = startingLevel
        self.progressManager = progressManager
        self._currentLevel = State(initialValue: startingLevel)
    }
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground").ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                gameHeader
                
                // Game content
                gameContent
            }
            
            // Level complete overlay
            if showLevelComplete {
                LevelCompleteOverlay(
                    level: currentLevel,
                    score: levelScore,
                    focusPoints: game.focusPointsReward,
                    hasNextLevel: currentLevel < difficulty.levelsCount,
                    onContinue: {
                        if currentLevel < difficulty.levelsCount {
                            withAnimation {
                                currentLevel += 1
                                showLevelComplete = false
                            }
                        } else {
                            showGameComplete = true
                            showLevelComplete = false
                        }
                    },
                    onExit: {
                        addPlayTime()
                        dismiss()
                    }
                )
            }
            
            // Game complete overlay
            if showGameComplete {
                GameCompleteOverlay(
                    difficulty: difficulty,
                    totalFocusPoints: game.focusPointsReward * difficulty.levelsCount,
                    onExit: {
                        addPlayTime()
                        dismiss()
                    }
                )
            }
        }
    }
    
    private var gameHeader: some View {
        HStack {
            Button(action: {
                addPlayTime()
                dismiss()
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color("SecondaryAccent"))
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color("MutedBrown")))
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(game.title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent"))
                
                Text("Level \(currentLevel) • \(difficulty.rawValue)")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent").opacity(0.6))
            }
            
            Spacer()
            
            // Balance spacer
            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color("MutedBrown").opacity(0.5))
    }
    
    @ViewBuilder
    private var gameContent: some View {
        switch game {
        case .precisionTiming:
            PrecisionTimingGameView(
                level: currentLevel,
                difficulty: difficulty,
                onComplete: handleLevelComplete
            )
        case .pathBalance:
            PathBalanceGameView(
                level: currentLevel,
                difficulty: difficulty,
                onComplete: handleLevelComplete
            )
        case .focusPattern:
            FocusPatternGameView(
                level: currentLevel,
                difficulty: difficulty,
                onComplete: handleLevelComplete
            )
        }
    }
    
    private func handleLevelComplete(success: Bool, score: Int, time: TimeInterval) {
        levelScore = score
        levelTime = time
        
        progressManager.updateLevelProgress(
            gameType: game,
            difficulty: difficulty,
            level: currentLevel,
            score: score,
            time: time,
            success: success
        )
        
        if success {
            withAnimation(.spring()) {
                showLevelComplete = true
            }
        }
    }
    
    private func addPlayTime() {
        let playTime = Date().timeIntervalSince(sessionStartTime)
        progressManager.addPlayTime(playTime)
    }
}

struct LevelCompleteOverlay: View {
    let level: Int
    let score: Int
    let focusPoints: Int
    let hasNextLevel: Bool
    let onContinue: () -> Void
    let onExit: () -> Void
    
    @State private var appear = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture { }
            
            VStack(spacing: 24) {
                // Success icon
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color("PrimaryAccent").opacity(0.4), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 60
                            )
                        )
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(Color("PrimaryAccent"))
                }
                .scaleEffect(appear ? 1 : 0.3)
                
                VStack(spacing: 8) {
                    Text("Level \(level) Complete")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(Color("SecondaryAccent"))
                    
                    Text("+\(focusPoints) Focus Points")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(Color("PrimaryAccent"))
                }
                .opacity(appear ? 1 : 0)
                
                VStack(spacing: 12) {
                    if hasNextLevel {
                        Button(action: onContinue) {
                            HStack {
                                Text("Next Level")
                                Image(systemName: "arrow.right")
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        
                        Button(action: onExit) {
                            Text("Exit")
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    } else {
                        Button(action: onExit) {
                            Text("Complete")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                }
                .padding(.horizontal, 40)
                .opacity(appear ? 1 : 0)
            }
            .padding(32)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                appear = true
            }
        }
    }
}

struct GameCompleteOverlay: View {
    let difficulty: Difficulty
    let totalFocusPoints: Int
    let onExit: () -> Void
    
    @State private var appear = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 32) {
                // Trophy icon
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color("PrimaryAccent").opacity(0.5), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 80
                            )
                        )
                        .frame(width: 160, height: 160)
                    
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 70))
                        .foregroundColor(Color("PrimaryAccent"))
                }
                .scaleEffect(appear ? 1 : 0.3)
                
                VStack(spacing: 12) {
                    Text("\(difficulty.rawValue) Complete!")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Color("SecondaryAccent"))
                    
                    Text("You've mastered all levels")
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .foregroundColor(Color("SecondaryAccent").opacity(0.7))
                    
                    HStack(spacing: 4) {
                        Image(systemName: "sparkles")
                        Text("\(totalFocusPoints) Total Focus Points Earned")
                    }
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(Color("PrimaryAccent"))
                    .padding(.top, 8)
                }
                .opacity(appear ? 1 : 0)
                
                Button(action: onExit) {
                    Text("Continue")
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 40)
                .opacity(appear ? 1 : 0)
            }
            .padding(32)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                appear = true
            }
        }
    }
}

#Preview {
    GameplayContainerView(
        game: .precisionTiming,
        difficulty: .easy,
        startingLevel: 1,
        progressManager: GameProgressManager.shared
    )
}

