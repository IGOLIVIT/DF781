//
//  FocusPatternGameView.swift
//  DF781
//

import SwiftUI

struct FocusPatternGameView: View {
    let level: Int
    let difficulty: Difficulty
    let onComplete: (Bool, Int, TimeInterval) -> Void
    
    @State private var gamePhase: GamePhase = .showing
    @State private var pattern: [Int] = []
    @State private var userInput: [Int] = []
    @State private var currentShowingIndex = 0
    @State private var currentRound = 0
    @State private var totalRounds: Int
    @State private var successfulRounds = 0
    @State private var highlightedSymbol: Int? = nil
    @State private var showFeedback = false
    @State private var lastRoundSuccess = false
    @State private var startTime = Date()
    @State private var inputEnabled = false
    
    private let symbols = ["circle.fill", "triangle.fill", "square.fill", "diamond.fill", "hexagon.fill", "star.fill", "heart.fill", "pentagon.fill"]
    private let gridSize = 4
    
    enum GamePhase {
        case showing, inputting, feedback, complete
    }
    
    // Game parameters
    private var patternLength: Int {
        let base: Int
        switch difficulty {
        case .easy: base = 3
        case .medium: base = 4
        case .hard: base = 5
        }
        return base + (level - 1) / 2
    }
    
    private var showDuration: Double {
        switch difficulty {
        case .easy: return 1.0
        case .medium: return 0.8
        case .hard: return 0.6
        }
    }
    
    private var roundsPerLevel: Int {
        switch difficulty {
        case .easy: return 3
        case .medium: return 4
        case .hard: return 5
        }
    }
    
    init(level: Int, difficulty: Difficulty, onComplete: @escaping (Bool, Int, TimeInterval) -> Void) {
        self.level = level
        self.difficulty = difficulty
        self.onComplete = onComplete
        
        let rounds: Int = {
            switch difficulty {
            case .easy: return 3
            case .medium: return 4
            case .hard: return 5
            }
        }()
        self._totalRounds = State(initialValue: rounds)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color("PrimaryBackground").ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Round progress
                    roundProgressView
                    
                    // Phase indicator
                    phaseIndicator
                    
                    Spacer()
                    
                    // Symbol grid
                    symbolGrid(geometry: geometry)
                    
                    Spacer()
                    
                    // Pattern display (what to match)
                    if gamePhase == .inputting {
                        inputProgressView
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                
                // Feedback overlay
                if showFeedback {
                    feedbackOverlay
                }
            }
        }
        .onAppear {
            startTime = Date()
            startNewRound()
        }
    }
    
    private var roundProgressView: some View {
        HStack(spacing: 8) {
            ForEach(0..<totalRounds, id: \.self) { round in
                Circle()
                    .fill(round < successfulRounds ? Color("PrimaryAccent") : Color("MutedBrown"))
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle()
                            .stroke(round == currentRound ? Color("PrimaryAccent") : Color.clear, lineWidth: 2)
                    )
            }
        }
        .padding(.top, 20)
    }
    
    private var phaseIndicator: some View {
        HStack(spacing: 8) {
            Image(systemName: phaseIcon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color("PrimaryAccent"))
            
            Text(phaseText)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(Color("SecondaryAccent"))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            Capsule()
                .fill(Color("MutedBrown"))
        )
    }
    
    private var phaseIcon: String {
        switch gamePhase {
        case .showing: return "eye.fill"
        case .inputting: return "hand.tap.fill"
        case .feedback, .complete: return "checkmark.circle.fill"
        }
    }
    
    private var phaseText: String {
        switch gamePhase {
        case .showing: return "Observe the sequence..."
        case .inputting: return "Recreate the pattern"
        case .feedback: return lastRoundSuccess ? "Correct!" : "Try again"
        case .complete: return "Complete!"
        }
    }
    
    private func symbolGrid(geometry: GeometryProxy) -> some View {
        let cellSize = min((geometry.size.width - 60) / CGFloat(gridSize), 80)
        
        return LazyVGrid(columns: Array(repeating: GridItem(.fixed(cellSize), spacing: 12), count: gridSize), spacing: 12) {
            ForEach(0..<(gridSize * gridSize), id: \.self) { index in
                SymbolCell(
                    symbolName: symbols[index % symbols.count],
                    isHighlighted: highlightedSymbol == index,
                    isSelected: userInput.contains(index),
                    size: cellSize
                ) {
                    handleCellTap(index: index)
                }
                .disabled(!inputEnabled)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color("MutedBrown").opacity(0.3))
        )
    }
    
    private var inputProgressView: some View {
        VStack(spacing: 8) {
            Text("Progress: \(userInput.count) / \(patternLength)")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(Color("SecondaryAccent").opacity(0.7))
            
            HStack(spacing: 4) {
                ForEach(0..<patternLength, id: \.self) { index in
                    Circle()
                        .fill(index < userInput.count ? Color("PrimaryAccent") : Color("MutedBrown"))
                        .frame(width: 10, height: 10)
                }
            }
        }
    }
    
    private var feedbackOverlay: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                Image(systemName: lastRoundSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(lastRoundSuccess ? Color.green : Color.red)
                
                Text(lastRoundSuccess ? "Pattern Matched!" : "Incorrect Pattern")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent"))
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color("MutedBrown"))
            )
        }
    }
    
    private func startNewRound() {
        gamePhase = .showing
        userInput = []
        inputEnabled = false
        highlightedSymbol = nil
        
        // Generate new pattern
        pattern = (0..<patternLength).map { _ in Int.random(in: 0..<(gridSize * gridSize)) }
        
        // Show pattern sequence
        showPatternSequence()
    }
    
    private func showPatternSequence() {
        currentShowingIndex = 0
        showNextInSequence()
    }
    
    private func showNextInSequence() {
        guard currentShowingIndex < pattern.count else {
            // Done showing, switch to input phase
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation {
                    gamePhase = .inputting
                    inputEnabled = true
                }
            }
            return
        }
        
        // Highlight current symbol
        withAnimation(.easeInOut(duration: 0.15)) {
            highlightedSymbol = pattern[currentShowingIndex]
        }
        
        // After show duration, unhighlight and move to next
        DispatchQueue.main.asyncAfter(deadline: .now() + showDuration) {
            withAnimation(.easeInOut(duration: 0.15)) {
                highlightedSymbol = nil
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                currentShowingIndex += 1
                showNextInSequence()
            }
        }
    }
    
    private func handleCellTap(index: Int) {
        guard inputEnabled && gamePhase == .inputting else { return }
        
        userInput.append(index)
        
        // Brief highlight feedback
        withAnimation(.easeInOut(duration: 0.1)) {
            highlightedSymbol = index
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.easeInOut(duration: 0.1)) {
                highlightedSymbol = nil
            }
        }
        
        // Check if pattern is complete
        if userInput.count == patternLength {
            inputEnabled = false
            checkPattern()
        }
    }
    
    private func checkPattern() {
        lastRoundSuccess = userInput == pattern
        
        if lastRoundSuccess {
            successfulRounds += 1
        }
        
        // Show feedback
        withAnimation(.spring()) {
            showFeedback = true
            gamePhase = .feedback
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation {
                showFeedback = false
            }
            
            // Check game completion
            if successfulRounds >= totalRounds {
                // Level complete
                let time = Date().timeIntervalSince(startTime)
                let accuracy = Double(successfulRounds) / Double(currentRound + 1)
                let score = Int(accuracy * 100)
                onComplete(true, score, time)
            } else if currentRound >= totalRounds + 1 {
                // Too many failures
                let time = Date().timeIntervalSince(startTime)
                onComplete(false, 0, time)
            } else {
                // Next round
                currentRound += 1
                startNewRound()
            }
        }
    }
}

struct SymbolCell: View {
    let symbolName: String
    let isHighlighted: Bool
    let isSelected: Bool
    let size: CGFloat
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(backgroundColor)
                    .frame(width: size, height: size)
                
                if isHighlighted {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color("PrimaryAccent"), lineWidth: 3)
                        .frame(width: size, height: size)
                }
                
                Image(systemName: symbolName)
                    .font(.system(size: size * 0.4))
                    .foregroundColor(symbolColor)
            }
        }
        .scaleEffect(isHighlighted ? 1.1 : 1.0)
        .animation(.spring(response: 0.2), value: isHighlighted)
    }
    
    private var backgroundColor: Color {
        if isHighlighted {
            return Color("PrimaryAccent").opacity(0.3)
        }
        return Color("MutedBrown")
    }
    
    private var symbolColor: Color {
        if isHighlighted {
            return Color("PrimaryAccent")
        }
        return Color("SecondaryAccent").opacity(0.7)
    }
}

#Preview {
    FocusPatternGameView(level: 1, difficulty: .easy) { success, score, time in
        print("Complete: \(success), Score: \(score), Time: \(time)")
    }
}

