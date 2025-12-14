//
//  GameDetailView.swift
//  DF781
//

import SwiftUI

struct GameDetailView: View {
    let game: GameType
    @ObservedObject var progressManager: GameProgressManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedDifficulty: Difficulty = .easy
    @State private var showGameplay = false
    @State private var appearAnimation = false
    
    private var unlockedLevel: Int {
        progressManager.getHighestUnlockedLevel(for: game, difficulty: selectedDifficulty)
    }
    
    private var completedLevels: Int {
        progressManager.completedLevelsCount(for: game, difficulty: selectedDifficulty)
    }
    
    var body: some View {
        ZStack {
            AnimatedBackgroundView()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Game icon and title
                    gameHeaderView
                        .padding(.top, 20)
                    
                    // Description
                    descriptionView
                    
                    // Difficulty selector
                    difficultySelector
                    
                    // Level grid
                    levelGridView
                    
                    // Start button
                    startButton
                        .padding(.bottom, 40)
                }
                .padding(.horizontal, 20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Back")
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                    }
                    .foregroundColor(Color("PrimaryAccent"))
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .fullScreenCover(isPresented: $showGameplay) {
            GameplayContainerView(
                game: game,
                difficulty: selectedDifficulty,
                startingLevel: unlockedLevel,
                progressManager: progressManager
            )
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                appearAnimation = true
            }
        }
    }
    
    private var gameHeaderView: some View {
        VStack(spacing: 16) {
            ZStack {
                // Glow effect
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("PrimaryAccent").opacity(0.4), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                    .blur(radius: 10)
                
                Circle()
                    .fill(Color("MutedBrown"))
                    .frame(width: 100, height: 100)
                
                Image(systemName: game.icon)
                    .font(.system(size: 44, weight: .medium))
                    .foregroundColor(Color("PrimaryAccent"))
            }
            .scaleEffect(appearAnimation ? 1 : 0.5)
            .opacity(appearAnimation ? 1 : 0)
            
            Text(game.title)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(Color("SecondaryAccent"))
                .opacity(appearAnimation ? 1 : 0)
        }
    }
    
    private var descriptionView: some View {
        Text(game.description)
            .font(.system(size: 16, weight: .regular, design: .rounded))
            .foregroundColor(Color("SecondaryAccent").opacity(0.8))
            .multilineTextAlignment(.center)
            .lineSpacing(4)
            .padding(.horizontal, 20)
            .opacity(appearAnimation ? 1 : 0)
    }
    
    private var difficultySelector: some View {
        VStack(spacing: 12) {
            Text("Select Difficulty")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(Color("SecondaryAccent").opacity(0.6))
            
            HStack(spacing: 12) {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    DifficultyButton(
                        difficulty: difficulty,
                        isSelected: selectedDifficulty == difficulty,
                        completedCount: progressManager.completedLevelsCount(for: game, difficulty: difficulty),
                        totalCount: difficulty.levelsCount
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            selectedDifficulty = difficulty
                        }
                    }
                }
            }
        }
        .opacity(appearAnimation ? 1 : 0)
    }
    
    private var levelGridView: some View {
        VStack(spacing: 12) {
            Text("Levels")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(Color("SecondaryAccent").opacity(0.6))
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 5), spacing: 12) {
                ForEach(1...selectedDifficulty.levelsCount, id: \.self) { level in
                    LevelCell(
                        level: level,
                        isCompleted: progressManager.getProgress(for: game, difficulty: selectedDifficulty, level: level).completed,
                        isUnlocked: level <= unlockedLevel,
                        isCurrent: level == unlockedLevel
                    )
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color("MutedBrown").opacity(0.5))
            )
        }
        .opacity(appearAnimation ? 1 : 0)
    }
    
    private var startButton: some View {
        VStack(spacing: 8) {
            Button(action: {
                showGameplay = true
            }) {
                HStack {
                    Text("Start Level \(unlockedLevel)")
                    Image(systemName: "arrow.right")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            
            Text("+\(game.focusPointsReward) Focus Points per level")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(Color("PrimaryAccent").opacity(0.7))
        }
        .opacity(appearAnimation ? 1 : 0)
    }
}

struct DifficultyButton: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let completedCount: Int
    let totalCount: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(difficulty.rawValue)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(isSelected ? Color("PrimaryBackground") : Color("SecondaryAccent"))
                
                Text("\(completedCount)/\(totalCount)")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(isSelected ? Color("PrimaryBackground").opacity(0.7) : Color("SecondaryAccent").opacity(0.5))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? difficulty.color : Color("MutedBrown"))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? Color.clear : difficulty.color.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

struct LevelCell: View {
    let level: Int
    let isCompleted: Bool
    let isUnlocked: Bool
    let isCurrent: Bool
    
    var body: some View {
        ZStack {
            if isCompleted {
                Circle()
                    .fill(Color("PrimaryAccent"))
                
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color("PrimaryBackground"))
            } else if isUnlocked {
                Circle()
                    .fill(isCurrent ? Color("PrimaryAccent").opacity(0.3) : Color("MutedBrown"))
                    .overlay(
                        Circle()
                            .stroke(Color("PrimaryAccent"), lineWidth: isCurrent ? 2 : 0)
                    )
                
                Text("\(level)")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(isCurrent ? Color("PrimaryAccent") : Color("SecondaryAccent"))
            } else {
                Circle()
                    .fill(Color("MutedBrown").opacity(0.5))
                
                Image(systemName: "lock.fill")
                    .font(.system(size: 12))
                    .foregroundColor(Color("SecondaryAccent").opacity(0.3))
            }
        }
        .frame(width: 44, height: 44)
    }
}

#Preview {
    NavigationStack {
        GameDetailView(game: .precisionTiming, progressManager: GameProgressManager.shared)
    }
}

