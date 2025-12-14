//
//  SettingsView.swift
//  DF781
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var progressManager: GameProgressManager
    @Environment(\.dismiss) private var dismiss
    @State private var showResetConfirmation = false
    @State private var resetComplete = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("PrimaryBackground").ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Statistics section
                        statisticsSection
                        
                        // Reset section
                        resetSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings")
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
            .alert("Reset All Progress?", isPresented: $showResetConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    resetProgress()
                }
            } message: {
                Text("This will permanently delete all your progress, including Focus Points, completed levels, and streaks. This action cannot be undone.")
            }
        }
    }
    
    private var statisticsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Statistics Summary")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent"))
                Spacer()
            }
            
            VStack(spacing: 0) {
                SettingsStatRow(title: "Stability Rank", value: progressManager.statistics.stabilityRank)
                Divider().background(Color("SecondaryAccent").opacity(0.1))
                
                SettingsStatRow(title: "Total Focus Points", value: "\(progressManager.statistics.totalFocusPoints)")
                Divider().background(Color("SecondaryAccent").opacity(0.1))
                
                SettingsStatRow(title: "Clarity Score", value: "\(progressManager.statistics.clarityScore)")
                Divider().background(Color("SecondaryAccent").opacity(0.1))
                
                SettingsStatRow(title: "Levels Completed", value: "\(progressManager.totalCompletedLevels())")
                Divider().background(Color("SecondaryAccent").opacity(0.1))
                
                SettingsStatRow(title: "Best Streak", value: "\(progressManager.statistics.bestStreak)")
                Divider().background(Color("SecondaryAccent").opacity(0.1))
                
                SettingsStatRow(title: "Current Streak", value: "\(progressManager.statistics.currentStreak)")
                Divider().background(Color("SecondaryAccent").opacity(0.1))
                
                SettingsStatRow(title: "Time Played", value: progressManager.formattedPlayTime())
                Divider().background(Color("SecondaryAccent").opacity(0.1))
                
                SettingsStatRow(
                    title: "Overall Accuracy",
                    value: String(format: "%.1f%%", progressManager.statistics.overallAccuracy * 100)
                )
                
                if let lastPlayed = progressManager.statistics.lastPlayedDate {
                    Divider().background(Color("SecondaryAccent").opacity(0.1))
                    SettingsStatRow(title: "Last Played", value: formatDate(lastPlayed))
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color("MutedBrown"))
            )
        }
    }
    
    private var resetSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Data Management")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent"))
                Spacer()
            }
            
            VStack(spacing: 16) {
                Text("Resetting your progress will delete all saved data permanently. Your rank, points, and completed levels will be erased.")
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent").opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
                
                Button(action: {
                    showResetConfirmation = true
                }) {
                    HStack {
                        Image(systemName: "trash.fill")
                        Text("Reset Progress")
                    }
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.red.opacity(0.8))
                    )
                }
                
                if resetComplete {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Color.green)
                        Text("Progress has been reset")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color.green)
                    }
                    .transition(.opacity.combined(with: .scale))
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color("MutedBrown"))
            )
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func resetProgress() {
        progressManager.resetAllProgress()
        
        withAnimation(.spring()) {
            resetComplete = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation {
                resetComplete = false
            }
        }
    }
}

struct SettingsStatRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(Color("SecondaryAccent").opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(Color("PrimaryAccent"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    SettingsView(progressManager: GameProgressManager.shared)
}

