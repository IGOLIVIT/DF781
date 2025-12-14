//
//  OnboardingView.swift
//  DF781
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var progressManager: GameProgressManager
    @State private var currentPage = 0
    @State private var appearAnimation = false
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "scope",
            title: "Focus Your Mind",
            subtitle: "Every step forward requires presence and attention. Clear your thoughts and prepare for the journey ahead.",
            accentSymbols: ["circle", "circle.fill", "circle.circle"]
        ),
        OnboardingPage(
            icon: "scale.3d",
            title: "Find Your Balance",
            subtitle: "Progress comes from equilibrium. Stay centered, breathe, and move with precision through each challenge.",
            accentSymbols: ["triangle", "diamond", "hexagon"]
        ),
        OnboardingPage(
            icon: "sparkles",
            title: "Master Your Path",
            subtitle: "The narrow path rewards patience and clarity. Begin your journey toward inner stillness.",
            accentSymbols: ["star", "star.fill", "star.circle"]
        )
    ]
    
    var body: some View {
        ZStack {
            // Animated background
            AnimatedBackgroundView()
            
            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index], isActive: currentPage == index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.5), value: currentPage)
                
                // Bottom section
                VStack(spacing: 24) {
                    // Page indicators
                    HStack(spacing: 12) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? Color("PrimaryAccent") : Color("SecondaryAccent").opacity(0.3))
                                .frame(width: index == currentPage ? 12 : 8, height: index == currentPage ? 12 : 8)
                                .animation(.spring(response: 0.3), value: currentPage)
                        }
                    }
                    
                    // Continue button
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            if currentPage < pages.count - 1 {
                                currentPage += 1
                            } else {
                                progressManager.completeOnboarding()
                            }
                        }
                    }) {
                        Text(currentPage < pages.count - 1 ? "Continue" : "Begin Journey")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 40)
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                appearAnimation = true
            }
        }
    }
}

struct OnboardingPage: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String
    let accentSymbols: [String]
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let isActive: Bool
    
    @State private var iconScale: CGFloat = 0.5
    @State private var textOpacity: Double = 0
    @State private var symbolsRotation: Double = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated icon with orbiting symbols
            ZStack {
                // Orbiting accent symbols
                ForEach(0..<page.accentSymbols.count, id: \.self) { index in
                    Image(systemName: page.accentSymbols[index])
                        .font(.system(size: 20))
                        .foregroundColor(Color("PrimaryAccent").opacity(0.6))
                        .offset(
                            x: cos(Double(index) * 2.094 + symbolsRotation) * 80,
                            y: sin(Double(index) * 2.094 + symbolsRotation) * 80
                        )
                }
                
                // Main icon
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color("PrimaryAccent").opacity(0.3), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 80
                            )
                        )
                        .frame(width: 160, height: 160)
                    
                    Image(systemName: page.icon)
                        .font(.system(size: 60, weight: .light))
                        .foregroundColor(Color("PrimaryAccent"))
                }
                .scaleEffect(iconScale)
            }
            .frame(height: 200)
            
            // Text content
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent"))
                    .multilineTextAlignment(.center)
                
                Text(page.subtitle)
                    .font(.system(size: 17, weight: .regular, design: .rounded))
                    .foregroundColor(Color("SecondaryAccent").opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
            }
            .opacity(textOpacity)
            
            Spacer()
            Spacer()
        }
        .onChange(of: isActive) { active in
            if active {
                animateIn()
            } else {
                resetAnimation()
            }
        }
        .onAppear {
            if isActive {
                animateIn()
            }
            
            // Continuous rotation for symbols
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                symbolsRotation = .pi * 2
            }
        }
    }
    
    private func animateIn() {
        iconScale = 0.5
        textOpacity = 0
        
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            iconScale = 1.0
        }
        
        withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
            textOpacity = 1.0
        }
    }
    
    private func resetAnimation() {
        iconScale = 0.5
        textOpacity = 0
    }
}

struct AnimatedBackgroundView: View {
    @State private var phase: CGFloat = 0
    
    var body: some View {
        ZStack {
            Color("PrimaryBackground")
            
            // Animated gradient blobs
            GeometryReader { geometry in
                ZStack {
                    // Blob 1
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color("PrimaryAccent").opacity(0.15), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 200
                            )
                        )
                        .frame(width: 400, height: 400)
                        .offset(
                            x: sin(phase) * 30 - 100,
                            y: cos(phase * 0.7) * 40 - 200
                        )
                    
                    // Blob 2
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color("MutedBrown").opacity(0.4), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 150
                            )
                        )
                        .frame(width: 300, height: 300)
                        .offset(
                            x: cos(phase * 0.8) * 40 + 100,
                            y: sin(phase * 0.6) * 50 + 300
                        )
                    
                    // Blob 3
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color("PrimaryAccent").opacity(0.08), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 180
                            )
                        )
                        .frame(width: 360, height: 360)
                        .offset(
                            x: sin(phase * 0.5) * 50,
                            y: cos(phase) * 30 + geometry.size.height / 2
                        )
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: true)) {
                phase = .pi * 2
            }
        }
    }
}

#Preview {
    OnboardingView(progressManager: GameProgressManager.shared)
}

