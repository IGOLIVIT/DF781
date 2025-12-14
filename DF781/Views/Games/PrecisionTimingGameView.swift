//
//  PrecisionTimingGameView.swift
//  DF781
//

import SwiftUI

struct PrecisionTimingGameView: View {
    let level: Int
    let difficulty: Difficulty
    let onComplete: (Bool, Int, TimeInterval) -> Void
    
    @State private var indicatorPosition: CGFloat = 0
    @State private var isMovingRight = true
    @State private var isRunning = true
    @State private var attempts = 0
    @State private var successfulAttempts = 0
    @State private var currentRound = 0
    @State private var totalRounds: Int
    @State private var startTime = Date()
    @State private var showResult = false
    @State private var lastAttemptSuccess = false
    @State private var feedbackOpacity: Double = 0
    
    // Timer-based animation for accurate position tracking
    @State private var animationStartTime: Date = Date()
    @State private var animationStartPosition: CGFloat = 0
    @State private var animationTargetPosition: CGFloat = 0
    @State private var animationDuration: Double = 0
    @State private var displayLink: CADisplayLink?
    
    private let barWidth: CGFloat = 300
    
    // Game parameters based on level and difficulty
    private var safeZoneWidth: CGFloat {
        let baseWidth: CGFloat = 80
        let levelReduction = CGFloat(level - 1) * 5
        let difficultyMultiplier: CGFloat = {
            switch difficulty {
            case .easy: return 1.0
            case .medium: return 0.8
            case .hard: return 0.6
            }
        }()
        return max(20, (baseWidth - levelReduction) * difficultyMultiplier)
    }
    
    private var speed: Double {
        let baseSpeed: Double = 1.5
        let levelIncrease = Double(level - 1) * 0.15
        let difficultyMultiplier: Double = {
            switch difficulty {
            case .easy: return 1.0
            case .medium: return 1.3
            case .hard: return 1.6
            }
        }()
        return baseSpeed + levelIncrease * difficultyMultiplier
    }
    
    private var safeZonePosition: CGFloat {
        // Calculate safe zone position - varies by round
        let positions: [CGFloat] = [0.5, 0.3, 0.7, 0.4, 0.6, 0.35, 0.65, 0.45, 0.55, 0.5]
        let index = currentRound % positions.count
        return positions[index]
    }
    
    private var roundsRequired: Int {
        switch difficulty {
        case .easy: return 3 + level
        case .medium: return 4 + level
        case .hard: return 5 + level
        }
    }
    
    init(level: Int, difficulty: Difficulty, onComplete: @escaping (Bool, Int, TimeInterval) -> Void) {
        self.level = level
        self.difficulty = difficulty
        self.onComplete = onComplete
        
        let rounds: Int = {
            switch difficulty {
            case .easy: return 3 + level
            case .medium: return 4 + level
            case .hard: return 5 + level
            }
        }()
        self._totalRounds = State(initialValue: rounds)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color("PrimaryBackground").ignoresSafeArea()
                
                VStack(spacing: 40) {
                    Spacer()
                    
                    // Round indicator
                    roundIndicator
                    
                    // Main game area
                    gameArea
                    
                    // Instructions
                    instructionsView
                    
                    Spacer()
                    
                    // Tap button
                    tapButton
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                
                // Feedback overlay
                feedbackOverlay
            }
        }
        .onAppear {
            startTime = Date()
            startIndicatorAnimation()
        }
        .onDisappear {
            stopDisplayLink()
        }
    }
    
    private var roundIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalRounds, id: \.self) { round in
                Circle()
                    .fill(round < successfulAttempts ? Color("PrimaryAccent") : Color("MutedBrown"))
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle()
                            .stroke(round == currentRound ? Color("PrimaryAccent") : Color.clear, lineWidth: 2)
                    )
            }
        }
    }
    
    private var gameArea: some View {
        ZStack {
            // Background bar
            RoundedRectangle(cornerRadius: 8)
                .fill(Color("MutedBrown"))
                .frame(width: barWidth, height: 60)
            
            // Safe zone
            let safeZoneX = (safeZonePosition - 0.5) * barWidth
            RoundedRectangle(cornerRadius: 6)
                .fill(Color("PrimaryAccent").opacity(0.3))
                .frame(width: safeZoneWidth, height: 52)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color("PrimaryAccent"), lineWidth: 2)
                )
                .offset(x: safeZoneX)
            
            // Moving indicator
            RoundedRectangle(cornerRadius: 4)
                .fill(Color("SecondaryAccent"))
                .frame(width: 8, height: 70)
                .shadow(color: Color("SecondaryAccent").opacity(0.5), radius: 8, x: 0, y: 0)
                .offset(x: indicatorPosition)
        }
        .frame(width: barWidth + 20, height: 80)
    }
    
    private var instructionsView: some View {
        Text("Stop the indicator inside the golden zone")
            .font(.system(size: 15, weight: .medium, design: .rounded))
            .foregroundColor(Color("SecondaryAccent").opacity(0.7))
            .multilineTextAlignment(.center)
    }
    
    private var tapButton: some View {
        Button(action: handleTap) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("PrimaryAccent"), Color("PrimaryAccent").opacity(0.7)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 60
                        )
                    )
                    .frame(width: 120, height: 120)
                    .shadow(color: Color("PrimaryAccent").opacity(0.4), radius: 20, x: 0, y: 10)
                
                Text("STOP")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Color("PrimaryBackground"))
            }
        }
        .disabled(!isRunning)
        .opacity(isRunning ? 1 : 0.5)
    }
    
    private var feedbackOverlay: some View {
        ZStack {
            if showResult {
                Image(systemName: lastAttemptSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(lastAttemptSuccess ? Color.green : Color.red)
                    .opacity(feedbackOpacity)
            }
        }
    }
    
    private func startIndicatorAnimation() {
        isRunning = true
        startDisplayLink()
    }
    
    private func startDisplayLink() {
        let halfWidth = barWidth / 2 - 4
        animationStartPosition = indicatorPosition
        animationTargetPosition = isMovingRight ? halfWidth : -halfWidth
        animationDuration = 2.0 / speed
        animationStartTime = Date()
        
        // Create and start CADisplayLink for smooth animation
        let link = CADisplayLink(target: DisplayLinkTarget { [self] in
            self.updateIndicatorPosition()
        }, selector: #selector(DisplayLinkTarget.update))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }
    
    private func updateIndicatorPosition() {
        guard isRunning else {
            stopDisplayLink()
            return
        }
        
        let elapsed = Date().timeIntervalSince(animationStartTime)
        let progress = min(elapsed / animationDuration, 1.0)
        
        // Linear interpolation
        indicatorPosition = animationStartPosition + (animationTargetPosition - animationStartPosition) * CGFloat(progress)
        
        if progress >= 1.0 {
            // Animation complete, reverse direction
            isMovingRight.toggle()
            startDisplayLink()
        }
    }
    
    private func stopDisplayLink() {
        displayLink?.invalidate()
        displayLink = nil
    }
    
    private func handleTap() {
        guard isRunning else { return }
        
        isRunning = false
        stopDisplayLink()
        attempts += 1
        
        // Check if indicator is in safe zone (position is now accurate due to CADisplayLink)
        let safeZoneCenter = (safeZonePosition - 0.5) * barWidth
        let safeZoneHalf = safeZoneWidth / 2
        let isInSafeZone = abs(indicatorPosition - safeZoneCenter) <= safeZoneHalf
        
        lastAttemptSuccess = isInSafeZone
        showResult = true
        
        withAnimation(.easeOut(duration: 0.2)) {
            feedbackOpacity = 1.0
        }
        
        if isInSafeZone {
            successfulAttempts += 1
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.easeIn(duration: 0.2)) {
                feedbackOpacity = 0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showResult = false
                
                if successfulAttempts >= totalRounds {
                    // Level complete
                    let time = Date().timeIntervalSince(startTime)
                    let accuracy = Double(successfulAttempts) / Double(attempts)
                    let score = Int(accuracy * 100)
                    onComplete(true, score, time)
                } else if !isInSafeZone && attempts >= totalRounds + 2 {
                    // Too many failures
                    let time = Date().timeIntervalSince(startTime)
                    onComplete(false, 0, time)
                } else {
                    // Next round
                    currentRound = successfulAttempts
                    indicatorPosition = isMovingRight ? barWidth / 2 - 4 : -(barWidth / 2 - 4)
                    startIndicatorAnimation()
                }
            }
        }
    }
}

// Helper class for CADisplayLink callback
private class DisplayLinkTarget {
    let callback: () -> Void
    
    init(callback: @escaping () -> Void) {
        self.callback = callback
    }
    
    @objc func update() {
        callback()
    }
}

#Preview {
    PrecisionTimingGameView(level: 1, difficulty: .easy) { success, score, time in
        print("Complete: \(success), Score: \(score), Time: \(time)")
    }
}

