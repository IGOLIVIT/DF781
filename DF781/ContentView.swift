//
//  ContentView.swift
//  DF781
//
//  Created by IGOR on 13/12/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var progressManager = GameProgressManager.shared
    
    var body: some View {
        ZStack {
            if progressManager.hasCompletedOnboarding {
                HomeView(progressManager: progressManager)
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
            } else {
                OnboardingView(progressManager: progressManager)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: progressManager.hasCompletedOnboarding)
    }
}

#Preview {
    ContentView()
}
