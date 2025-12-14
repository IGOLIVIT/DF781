//
//  HomeView.swift
//  DF781
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var progressManager: GameProgressManager
    @State private var selectedGame: GameType?
    @State private var showProgress = false
    @State private var showSettings = false
    @State private var cardsAppeared = false
    @State private var navigationPath = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            ZStack {
                AnimatedBackgroundView()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Header
                        headerView
                            .padding(.top, 20)
                        
                        // Stats summary
                        statsSummaryView
                            .padding(.horizontal, 20)
                        
                        // Game cards
                        VStack(spacing: 16) {
                            ForEach(Array(GameType.allCases.enumerated()), id: \.element.id) { index, game in
                                GameCardView(
                                    game: game,
                                    progressManager: progressManager,
                                    onTap: {
                                        navigationPath.append(game)
                                    }
                                )
                                .opacity(cardsAppeared ? 1 : 0)
                                .offset(y: cardsAppeared ? 0 : 30)
                                .animation(
                                    .spring(response: 0.5, dampingFraction: 0.8)
                                    .delay(Double(index) * 0.1),
                                    value: cardsAppeared
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationDestination(for: GameType.self) { game in
                GameDetailView(game: game, progressManager: progressManager)
            }
            .sheet(isPresented: $showProgress) {
                ProgressView(progressManager: progressManager)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(progressManager: progressManager)
            }
        }
        .onAppear {
            withAnimation {
                cardsAppeared = true
            }
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome Back")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent").opacity(0.7))
                
                Text(progressManager.statistics.stabilityRank)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color("PrimaryAccent"))
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                Button(action: { showProgress = true }) {
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Color("SecondaryAccent"))
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(Color("MutedBrown"))
                        )
                }
                
                Button(action: { showSettings = true }) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Color("SecondaryAccent"))
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(Color("MutedBrown"))
                        )
                }
            }
        }
        .padding(.horizontal, 20)
    }
    
    private var statsSummaryView: some View {
        HStack(spacing: 0) {
            StatItem(
                title: "Focus Points",
                value: "\(progressManager.statistics.totalFocusPoints)",
                icon: "sparkles"
            )
            
            Divider()
                .frame(height: 40)
                .background(Color("SecondaryAccent").opacity(0.2))
            
            StatItem(
                title: "Best Streak",
                value: "\(progressManager.statistics.bestStreak)",
                icon: "flame.fill"
            )
            
            Divider()
                .frame(height: 40)
                .background(Color("SecondaryAccent").opacity(0.2))
            
            StatItem(
                title: "Clarity",
                value: "\(progressManager.statistics.clarityScore)",
                icon: "eye.fill"
            )
        }
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("MutedBrown").opacity(0.8))
        )
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color("PrimaryAccent"))
            
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(Color("SecondaryAccent"))
            
            Text(title)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(Color("SecondaryAccent").opacity(0.6))
        }
        .frame(maxWidth: .infinity)
    }
}

struct GameCardView: View {
    let game: GameType
    let progressManager: GameProgressManager
    let onTap: () -> Void
    
    @State private var isPressed = false
    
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
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 16) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [Color("PrimaryAccent").opacity(0.3), Color("PrimaryAccent").opacity(0.1)],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 30
                                )
                            )
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: game.icon)
                            .font(.system(size: 26, weight: .medium))
                            .foregroundColor(Color("PrimaryAccent"))
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(game.title)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(Color("SecondaryAccent"))
                        
                        Text("\(completedLevels)/\(totalLevels) levels")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color("SecondaryAccent").opacity(0.6))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color("PrimaryAccent").opacity(0.7))
                }
                
                // Description
                Text(game.description)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent").opacity(0.7))
                    .lineLimit(2)
                    .lineSpacing(2)
                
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
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color("MutedBrown"))
                    .shadow(color: Color.black.opacity(0.3), radius: 15, x: 0, y: 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: [Color("PrimaryAccent").opacity(0.2), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                }
        )
    }
}

#Preview {
    HomeView(progressManager: GameProgressManager.shared)
}

