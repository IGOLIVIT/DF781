//
//  PathBalanceGameView.swift
//  DF781
//

import SwiftUI

struct PathBalanceGameView: View {
    let level: Int
    let difficulty: Difficulty
    let onComplete: (Bool, Int, TimeInterval) -> Void
    
    @State private var objectPosition: CGFloat = 0 // -1 to 1
    @State private var targetPosition: CGFloat = 0
    @State private var environmentShift: CGFloat = 0
    @State private var isRunning = true
    @State private var timeRemaining: Double
    @State private var score: Int = 0
    @State private var startTime = Date()
    @State private var balanceTimer: Timer?
    @State private var shiftTimer: Timer?
    @State private var showFeedback = false
    @State private var feedbackType: FeedbackType = .centered
    
    private let centerZoneWidth: CGFloat = 0.3
    
    enum FeedbackType {
        case centered, drifting, danger
    }
    
    // Game parameters
    private var gameDuration: Double {
        switch difficulty {
        case .easy: return 15.0 + Double(level) * 2
        case .medium: return 20.0 + Double(level) * 2
        case .hard: return 25.0 + Double(level) * 3
        }
    }
    
    private var shiftIntensity: CGFloat {
        let base: CGFloat = 0.02
        let levelAdd = CGFloat(level) * 0.005
        let diffMult: CGFloat = {
            switch difficulty {
            case .easy: return 1.0
            case .medium: return 1.4
            case .hard: return 1.8
            }
        }()
        return (base + levelAdd) * diffMult
    }
    
    private var shiftFrequency: Double {
        switch difficulty {
        case .easy: return 2.0
        case .medium: return 1.5
        case .hard: return 1.0
        }
    }
    
    private var driftSpeed: CGFloat {
        switch difficulty {
        case .easy: return 0.008
        case .medium: return 0.012
        case .hard: return 0.018
        }
    }
    
    init(level: Int, difficulty: Difficulty, onComplete: @escaping (Bool, Int, TimeInterval) -> Void) {
        self.level = level
        self.difficulty = difficulty
        self.onComplete = onComplete
        
        let duration: Double = {
            switch difficulty {
            case .easy: return 15.0 + Double(level) * 2
            case .medium: return 20.0 + Double(level) * 2
            case .hard: return 25.0 + Double(level) * 3
            }
        }()
        self._timeRemaining = State(initialValue: duration)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color("PrimaryBackground").ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Timer and score
                    headerView
                    
                    Spacer()
                    
                    // Balance visualization
                    balanceVisualization(geometry: geometry)
                    
                    // Status indicator
                    statusIndicator
                    
                    Spacer()
                    
                    // Control buttons
                    controlButtons
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
            }
        }
        .onAppear {
            startGame()
        }
        .onDisappear {
            stopTimers()
        }
    }
    
    private var headerView: some View {
        HStack {
            // Timer
            VStack(alignment: .leading, spacing: 4) {
                Text("Time")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent").opacity(0.6))
                
                Text(String(format: "%.1f", max(0, timeRemaining)))
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundColor(timeRemaining < 5 ? Color.red : Color("SecondaryAccent"))
            }
            
            Spacer()
            
            // Score
            VStack(alignment: .trailing, spacing: 4) {
                Text("Balance Score")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent").opacity(0.6))
                
                Text("\(score)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Color("PrimaryAccent"))
            }
        }
        .padding(.top, 20)
    }
    
    private func balanceVisualization(geometry: GeometryProxy) -> some View {
        let width = min(geometry.size.width - 40, 320)
        
        return ZStack {
            // Background track
            RoundedRectangle(cornerRadius: 30)
                .fill(Color("MutedBrown"))
                .frame(width: width, height: 200)
            
            // Center safe zone
            RoundedRectangle(cornerRadius: 20)
                .fill(Color("PrimaryAccent").opacity(0.2))
                .frame(width: width * centerZoneWidth, height: 180)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color("PrimaryAccent").opacity(0.5), lineWidth: 2)
                )
            
            // Danger zones
            HStack {
                Rectangle()
                    .fill(Color.red.opacity(0.2))
                    .frame(width: 30, height: 180)
                Spacer()
                Rectangle()
                    .fill(Color.red.opacity(0.2))
                    .frame(width: 30, height: 180)
            }
            .frame(width: width - 20)
            
            // Balance object
            let objectX = objectPosition * (width / 2 - 30)
            ZStack {
                // Glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [glowColor.opacity(0.5), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 40
                        )
                    )
                    .frame(width: 80, height: 80)
                
                // Object
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color("SecondaryAccent"), Color("SecondaryAccent").opacity(0.8)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 50, height: 50)
                    .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
                
                // Inner detail
                Circle()
                    .fill(Color("PrimaryAccent").opacity(0.3))
                    .frame(width: 20, height: 20)
            }
            .offset(x: objectX)
            
            // Environment shift indicator
            Image(systemName: environmentShift > 0 ? "arrow.right" : "arrow.left")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Color("PrimaryAccent").opacity(Double(abs(environmentShift)) * 10.0))
                .offset(y: 120)
                .opacity(abs(environmentShift) > 0.02 ? 1 : 0)
        }
    }
    
    private var glowColor: Color {
        let absPos = abs(objectPosition)
        if absPos < centerZoneWidth / 2 {
            return Color("PrimaryAccent")
        } else if absPos > 0.8 {
            return Color.red
        } else {
            return Color.orange
        }
    }
    
    private var statusIndicator: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(statusColor)
                .frame(width: 12, height: 12)
            
            Text(statusText)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(Color("SecondaryAccent"))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(Color("MutedBrown"))
        )
    }
    
    private var statusColor: Color {
        let absPos = abs(objectPosition)
        if absPos < centerZoneWidth / 2 {
            return Color.green
        } else if absPos > 0.7 {
            return Color.red
        } else {
            return Color.orange
        }
    }
    
    private var statusText: String {
        let absPos = abs(objectPosition)
        if absPos < centerZoneWidth / 2 {
            return "Centered"
        } else if absPos > 0.7 {
            return "Danger!"
        } else {
            return "Drifting..."
        }
    }
    
    private var controlButtons: some View {
        HStack(spacing: 40) {
            // Left button
            Button(action: { nudgeLeft() }) {
                ZStack {
                    Circle()
                        .fill(Color("MutedBrown"))
                        .frame(width: 80, height: 80)
                        .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
                    
                    Image(systemName: "chevron.left")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundColor(Color("PrimaryAccent"))
                }
            }
            .disabled(!isRunning)
            
            // Right button
            Button(action: { nudgeRight() }) {
                ZStack {
                    Circle()
                        .fill(Color("MutedBrown"))
                        .frame(width: 80, height: 80)
                        .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundColor(Color("PrimaryAccent"))
                }
            }
            .disabled(!isRunning)
        }
        .padding(.bottom, 20)
    }
    
    private func startGame() {
        startTime = Date()
        isRunning = true
        
        // Balance update timer
        balanceTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            updateBalance()
        }
        
        // Environment shift timer
        shiftTimer = Timer.scheduledTimer(withTimeInterval: shiftFrequency, repeats: true) { _ in
            changeEnvironmentShift()
        }
    }
    
    private func updateBalance() {
        guard isRunning else { return }
        
        timeRemaining -= 0.05
        
        // Apply environment drift
        withAnimation(.linear(duration: 0.05)) {
            objectPosition += environmentShift * driftSpeed
            objectPosition = max(-1, min(1, objectPosition))
        }
        
        // Update score based on position
        if abs(objectPosition) < centerZoneWidth / 2 {
            score += 2
        } else if abs(objectPosition) < 0.5 {
            score += 1
        }
        
        // Check for failure
        if abs(objectPosition) >= 1.0 {
            endGame(success: false)
            return
        }
        
        // Check for time completion
        if timeRemaining <= 0 {
            endGame(success: true)
        }
    }
    
    private func changeEnvironmentShift() {
        guard isRunning else { return }
        
        withAnimation(.easeInOut(duration: 0.5)) {
            // Random shift direction with intensity based on level
            let randomShift = CGFloat.random(in: -1...1) * shiftIntensity
            environmentShift = randomShift
        }
    }
    
    private func nudgeLeft() {
        guard isRunning else { return }
        withAnimation(.spring(response: 0.2)) {
            objectPosition -= 0.1
            objectPosition = max(-1, objectPosition)
        }
    }
    
    private func nudgeRight() {
        guard isRunning else { return }
        withAnimation(.spring(response: 0.2)) {
            objectPosition += 0.1
            objectPosition = min(1, objectPosition)
        }
    }
    
    private func endGame(success: Bool) {
        isRunning = false
        stopTimers()
        
        let time = Date().timeIntervalSince(startTime)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            onComplete(success, score, time)
        }
    }
    
    private func stopTimers() {
        balanceTimer?.invalidate()
        balanceTimer = nil
        shiftTimer?.invalidate()
        shiftTimer = nil
    }
}

#Preview {
    PathBalanceGameView(level: 1, difficulty: .easy) { success, score, time in
        print("Complete: \(success), Score: \(score), Time: \(time)")
    }
}

