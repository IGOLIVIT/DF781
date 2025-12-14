//
//  GameProgressManager.swift
//  DF781
//

import Foundation
import SwiftUI
import Combine

class GameProgressManager: ObservableObject {
    static let shared = GameProgressManager()
    
    @Published var statistics: GameStatistics
    @Published var levelProgress: [String: LevelProgress]
    @Published var hasCompletedOnboarding: Bool
    
    private let statisticsKey = "game_statistics"
    private let levelProgressKey = "level_progress"
    private let onboardingKey = "onboarding_completed"
    
    private init() {
        // Load statistics
        if let data = UserDefaults.standard.data(forKey: statisticsKey),
           let stats = try? JSONDecoder().decode(GameStatistics.self, from: data) {
            self.statistics = stats
        } else {
            self.statistics = GameStatistics()
        }
        
        // Load level progress
        if let data = UserDefaults.standard.data(forKey: levelProgressKey),
           let progress = try? JSONDecoder().decode([String: LevelProgress].self, from: data) {
            self.levelProgress = progress
        } else {
            self.levelProgress = [:]
        }
        
        // Load onboarding status
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
    }
    
    // MARK: - Save Methods
    private func saveStatistics() {
        if let data = try? JSONEncoder().encode(statistics) {
            UserDefaults.standard.set(data, forKey: statisticsKey)
        }
    }
    
    private func saveLevelProgress() {
        if let data = try? JSONEncoder().encode(levelProgress) {
            UserDefaults.standard.set(data, forKey: levelProgressKey)
        }
    }
    
    // MARK: - Public Methods
    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingKey)
    }
    
    func getProgress(for gameType: GameType, difficulty: Difficulty, level: Int) -> LevelProgress {
        let key = "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)"
        if let progress = levelProgress[key] {
            return progress
        }
        let newProgress = LevelProgress(gameType: gameType, difficulty: difficulty, level: level)
        return newProgress
    }
    
    func getHighestUnlockedLevel(for gameType: GameType, difficulty: Difficulty) -> Int {
        var highestCompleted = 0
        for level in 1...difficulty.levelsCount {
            let progress = getProgress(for: gameType, difficulty: difficulty, level: level)
            if progress.completed {
                highestCompleted = level
            }
        }
        return min(highestCompleted + 1, difficulty.levelsCount)
    }
    
    func completedLevelsCount(for gameType: GameType, difficulty: Difficulty) -> Int {
        var count = 0
        for level in 1...difficulty.levelsCount {
            let progress = getProgress(for: gameType, difficulty: difficulty, level: level)
            if progress.completed {
                count += 1
            }
        }
        return count
    }
    
    func updateLevelProgress(gameType: GameType, difficulty: Difficulty, level: Int, score: Int, time: TimeInterval, success: Bool) {
        let key = "\(gameType.rawValue)_\(difficulty.rawValue)_\(level)"
        var progress = getProgress(for: gameType, difficulty: difficulty, level: level)
        
        progress.attempts += 1
        
        if success {
            let wasCompleted = progress.completed
            progress.completed = true
            progress.bestScore = max(progress.bestScore, score)
            
            if progress.completionTime == nil || time < progress.completionTime! {
                progress.completionTime = time
            }
            
            // Update statistics
            if !wasCompleted {
                statistics.totalLevelsCompleted += 1
                statistics.currentStreak += 1
                statistics.bestStreak = max(statistics.bestStreak, statistics.currentStreak)
            }
            
            statistics.totalFocusPoints += gameType.focusPointsReward
        } else {
            statistics.currentStreak = 0
        }
        
        levelProgress[key] = progress
        
        // Update game play count
        statistics.gamesPlayed[gameType, default: 0] += 1
        statistics.lastPlayedDate = Date()
        
        saveLevelProgress()
        saveStatistics()
    }
    
    func addPlayTime(_ time: TimeInterval) {
        statistics.totalPlayTime += time
        saveStatistics()
    }
    
    func updateAccuracy(_ accuracy: Double) {
        let currentTotal = statistics.overallAccuracy * Double(statistics.totalLevelsCompleted)
        let newTotal = currentTotal + accuracy
        if statistics.totalLevelsCompleted > 0 {
            statistics.overallAccuracy = newTotal / Double(statistics.totalLevelsCompleted + 1)
        } else {
            statistics.overallAccuracy = accuracy
        }
        saveStatistics()
    }
    
    func resetAllProgress() {
        statistics = GameStatistics()
        levelProgress = [:]
        
        saveStatistics()
        saveLevelProgress()
    }
    
    // MARK: - Statistics Helpers
    func totalCompletedLevels() -> Int {
        return levelProgress.values.filter { $0.completed }.count
    }
    
    func totalLevelsAvailable() -> Int {
        var total = 0
        for _ in GameType.allCases {
            for difficulty in Difficulty.allCases {
                total += difficulty.levelsCount
            }
        }
        return total
    }
    
    func formattedPlayTime() -> String {
        let hours = Int(statistics.totalPlayTime) / 3600
        let minutes = (Int(statistics.totalPlayTime) % 3600) / 60
        let seconds = Int(statistics.totalPlayTime) % 60
        
        if hours > 0 {
            return String(format: "%dh %dm", hours, minutes)
        } else if minutes > 0 {
            return String(format: "%dm %ds", minutes, seconds)
        } else {
            return String(format: "%ds", seconds)
        }
    }
}

