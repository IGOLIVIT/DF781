//
//  GameModels.swift
//  DF781
//

import Foundation
import SwiftUI

// MARK: - Difficulty
enum Difficulty: String, CaseIterable, Codable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var levelsCount: Int {
        switch self {
        case .easy: return 5
        case .medium: return 7
        case .hard: return 10
        }
    }
    
    var color: Color {
        switch self {
        case .easy: return Color.green.opacity(0.8)
        case .medium: return Color("PrimaryAccent")
        case .hard: return Color.red.opacity(0.8)
        }
    }
}

// MARK: - Game Type
enum GameType: String, CaseIterable, Codable, Identifiable, Hashable {
    case precisionTiming = "precisionTiming"
    case pathBalance = "pathBalance"
    case focusPattern = "focusPattern"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .precisionTiming: return "Precision Timing"
        case .pathBalance: return "Path Balance"
        case .focusPattern: return "Focus Pattern"
        }
    }
    
    var description: String {
        switch self {
        case .precisionTiming:
            return "Stop the moving indicator within the safe zone. As you progress, zones shrink and speed increases. Master your timing."
        case .pathBalance:
            return "Keep the abstract form centered as the environment shifts. Tap to maintain equilibrium through increasingly challenging sequences."
        case .focusPattern:
            return "Observe brief sequences of abstract symbols. Reconstruct the pattern with precision. Train your perception and attention."
        }
    }
    
    var icon: String {
        switch self {
        case .precisionTiming: return "scope"
        case .pathBalance: return "scale.3d"
        case .focusPattern: return "eye.circle"
        }
    }
    
    var focusPointsReward: Int {
        switch self {
        case .precisionTiming: return 10
        case .pathBalance: return 15
        case .focusPattern: return 20
        }
    }
}

// MARK: - Level Progress
struct LevelProgress: Codable, Identifiable {
    var id: String { "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)" }
    let gameType: GameType
    let difficulty: Difficulty
    let level: Int
    var completed: Bool
    var bestScore: Int
    var completionTime: TimeInterval?
    var attempts: Int
    
    init(gameType: GameType, difficulty: Difficulty, level: Int) {
        self.gameType = gameType
        self.difficulty = difficulty
        self.level = level
        self.completed = false
        self.bestScore = 0
        self.completionTime = nil
        self.attempts = 0
    }
}

// MARK: - Game Statistics
struct GameStatistics: Codable {
    var totalFocusPoints: Int = 0
    var totalLevelsCompleted: Int = 0
    var totalPlayTime: TimeInterval = 0
    var bestStreak: Int = 0
    var currentStreak: Int = 0
    var overallAccuracy: Double = 0
    var gamesPlayed: [GameType: Int] = [:]
    var lastPlayedDate: Date?
    
    var stabilityRank: String {
        if totalFocusPoints >= 500 { return "Master" }
        if totalFocusPoints >= 300 { return "Expert" }
        if totalFocusPoints >= 150 { return "Adept" }
        if totalFocusPoints >= 50 { return "Apprentice" }
        return "Novice"
    }
    
    var clarityScore: Int {
        let baseScore = totalFocusPoints
        let streakBonus = bestStreak * 5
        let accuracyBonus = Int(overallAccuracy * 100)
        return baseScore + streakBonus + accuracyBonus
    }
}

// MARK: - Game Session
struct GameSession {
    let gameType: GameType
    let difficulty: Difficulty
    var currentLevel: Int
    var score: Int
    var startTime: Date
    var attempts: Int
    var successfulAttempts: Int
    
    var accuracy: Double {
        guard attempts > 0 else { return 0 }
        return Double(successfulAttempts) / Double(attempts)
    }
    
    init(gameType: GameType, difficulty: Difficulty, startingLevel: Int = 1) {
        self.gameType = gameType
        self.difficulty = difficulty
        self.currentLevel = startingLevel
        self.score = 0
        self.startTime = Date()
        self.attempts = 0
        self.successfulAttempts = 0
    }
}

