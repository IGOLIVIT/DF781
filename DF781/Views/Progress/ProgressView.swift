//
//  ProgressView.swift
//  DF781
//

import SwiftUI

struct ProgressView: View {
    @ObservedObject var progressManager: GameProgressManager
    @Environment(\.dismiss) private var dismiss
    @State private var selectedGame: GameType?
    @State private var appearAnimation = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("PrimaryBackground").ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Overall stats
                        overallStatsCard
                        
                        // Rank card
                        rankCard
                        
                        // Game-specific progress
                        gameProgressSection
                        
                        // Achievements section
                        achievementsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Progress")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(Color("SecondaryAccent"))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(Color("SecondaryAccent").opacity(0.6))
                    }
                }
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.5)) {
                    appearAnimation = true
                }
            }
        }
    }
    
    private var overallStatsCard: some View {
        VStack(spacing: 20) {
            HStack {
                Text("Overall Statistics")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent"))
                Spacer()
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
                StatCard(
                    title: "Focus Points",
                    value: "\(progressManager.statistics.totalFocusPoints)",
                    icon: "sparkles",
                    color: Color("PrimaryAccent")
                )
                
                StatCard(
                    title: "Levels Completed",
                    value: "\(progressManager.totalCompletedLevels())/\(progressManager.totalLevelsAvailable())",
                    icon: "flag.fill",
                    color: Color.green
                )
                
                StatCard(
                    title: "Best Streak",
                    value: "\(progressManager.statistics.bestStreak)",
                    icon: "flame.fill",
                    color: Color.orange
                )
                
                StatCard(
                    title: "Time Played",
                    value: progressManager.formattedPlayTime(),
                    icon: "clock.fill",
                    color: Color.blue
                )
            }
        }
        .cardStyle()
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 20)
    }
    
    private var rankCard: some View {
        HStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("PrimaryAccent").opacity(0.4), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 40
                        )
                    )
                    .frame(width: 80, height: 80)
                
                Image(systemName: rankIcon)
                    .font(.system(size: 36))
                    .foregroundColor(Color("PrimaryAccent"))
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text("Stability Rank")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent").opacity(0.6))
                
                Text(progressManager.statistics.stabilityRank)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color("PrimaryAccent"))
                
                Text("Clarity Score: \(progressManager.statistics.clarityScore)")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent").opacity(0.7))
            }
            
            Spacer()
        }
        .cardStyle()
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 20)
        .animation(.easeOut(duration: 0.5).delay(0.1), value: appearAnimation)
    }
    
    private var rankIcon: String {
        switch progressManager.statistics.stabilityRank {
        case "Master": return "crown.fill"
        case "Expert": return "star.circle.fill"
        case "Adept": return "shield.fill"
        case "Apprentice": return "leaf.fill"
        default: return "circle.fill"
        }
    }
    
    private var gameProgressSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Game Progress")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent"))
                Spacer()
            }
            
            ForEach(GameType.allCases) { game in
                GameProgressCard(game: game, progressManager: progressManager)
            }
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 20)
        .animation(.easeOut(duration: 0.5).delay(0.2), value: appearAnimation)
    }
    
    private var achievementsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Milestones")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent"))
                Spacer()
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                MilestoneCell(
                    title: "First Steps",
                    icon: "1.circle.fill",
                    isUnlocked: progressManager.statistics.totalLevelsCompleted >= 1
                )
                
                MilestoneCell(
                    title: "Focused",
                    icon: "5.circle.fill",
                    isUnlocked: progressManager.statistics.totalLevelsCompleted >= 5
                )
                
                MilestoneCell(
                    title: "Dedicated",
                    icon: "10.circle.fill",
                    isUnlocked: progressManager.statistics.totalLevelsCompleted >= 10
                )
                
                MilestoneCell(
                    title: "On Fire",
                    icon: "flame.fill",
                    isUnlocked: progressManager.statistics.bestStreak >= 5
                )
                
                MilestoneCell(
                    title: "Precise",
                    icon: "scope",
                    isUnlocked: progressManager.statistics.overallAccuracy >= 0.8
                )
                
                MilestoneCell(
                    title: "Master",
                    icon: "crown.fill",
                    isUnlocked: progressManager.statistics.totalFocusPoints >= 500
                )
            }
        }
        .cardStyle()
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 20)
        .animation(.easeOut(duration: 0.5).delay(0.3), value: appearAnimation)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(Color("SecondaryAccent"))
            
            Text(title)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(Color("SecondaryAccent").opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color("PrimaryBackground").opacity(0.5))
        )
    }
}

struct GameProgressCard: View {
    let game: GameType
    let progressManager: GameProgressManager
    
    private var totalLevels: Int {
        Difficulty.allCases.reduce(0) { $0 + $1.levelsCount }
    }
    
    private var completedLevels: Int {
        Difficulty.allCases.reduce(0) { sum, diff in
            sum + progressManager.completedLevelsCount(for: game, difficulty: diff)
        }
    }
    
    private var progressPercentage: Double {
        guard totalLevels > 0 else { return 0 }
        return Double(completedLevels) / Double(totalLevels)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: game.icon)
                    .font(.system(size: 24))
                    .foregroundColor(Color("PrimaryAccent"))
                    .frame(width: 40)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(game.title)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(Color("SecondaryAccent"))
                    
                    Text("\(completedLevels)/\(totalLevels) levels")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(Color("SecondaryAccent").opacity(0.6))
                }
                
                Spacer()
                
                Text("\(Int(progressPercentage * 100))%")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color("PrimaryAccent"))
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color("PrimaryBackground"))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [Color("PrimaryAccent"), Color("PrimaryAccent").opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * progressPercentage, height: 8)
                }
            }
            .frame(height: 8)
            
            // Difficulty breakdown
            HStack(spacing: 20) {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    let completed = progressManager.completedLevelsCount(for: game, difficulty: difficulty)
                    let total = difficulty.levelsCount
                    
                    HStack(spacing: 4) {
                        Circle()
                            .fill(difficulty.color)
                            .frame(width: 8, height: 8)
                        
                        Text("\(completed)/\(total)")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(Color("SecondaryAccent").opacity(0.6))
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("MutedBrown"))
        )
    }
}

struct MilestoneCell: View {
    let title: String
    let icon: String
    let isUnlocked: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? Color("PrimaryAccent").opacity(0.2) : Color("MutedBrown"))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(isUnlocked ? Color("PrimaryAccent") : Color("SecondaryAccent").opacity(0.3))
            }
            
            Text(title)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(isUnlocked ? Color("SecondaryAccent") : Color("SecondaryAccent").opacity(0.4))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

#Preview {
    ProgressView(progressManager: GameProgressManager.shared)
}

