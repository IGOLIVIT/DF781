//
//  AppColors.swift
//  DF781
//

import SwiftUI

// Note: Color assets are automatically available via Color("ColorName") or Color.colorName
// Xcode generates symbols automatically, so we only need custom extensions

extension Color {
    static let glowAccent = Color("PrimaryAccent").opacity(0.3)
}

// MARK: - Background Gradient Modifier
struct AppBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    Color("PrimaryBackground")
                    
                    // Subtle gradient overlay
                    LinearGradient(
                        colors: [
                            Color("MutedBrown").opacity(0.3),
                            Color.clear,
                            Color("PrimaryAccent").opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    
                    // Subtle noise texture simulation
                    GeometryReader { geo in
                        Canvas { context, size in
                            for _ in 0..<100 {
                                let x = CGFloat.random(in: 0...size.width)
                                let y = CGFloat.random(in: 0...size.height)
                                let opacity = Double.random(in: 0.01...0.03)
                                
                                context.fill(
                                    Path(ellipseIn: CGRect(x: x, y: y, width: 2, height: 2)),
                                    with: .color(Color.white.opacity(opacity))
                                )
                            }
                        }
                    }
                }
                .ignoresSafeArea()
            )
    }
}

extension View {
    func appBackground() -> some View {
        modifier(AppBackgroundModifier())
    }
}

// MARK: - Card Style
struct CardStyle: ViewModifier {
    var padding: CGFloat = 20
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color("MutedBrown"))
                    .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color("PrimaryAccent").opacity(0.1), lineWidth: 1)
            )
    }
}

extension View {
    func cardStyle(padding: CGFloat = 20) -> some View {
        modifier(CardStyle(padding: padding))
    }
}

// MARK: - Primary Button Style
struct PrimaryButtonStyle: ButtonStyle {
    var isEnabled: Bool = true
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .semibold, design: .rounded))
            .foregroundColor(Color("PrimaryBackground"))
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: isEnabled ? [Color("PrimaryAccent"), Color("PrimaryAccent").opacity(0.8)] : [Color.gray, Color.gray.opacity(0.8)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: (isEnabled ? Color("PrimaryAccent") : Color.gray).opacity(0.4), radius: configuration.isPressed ? 2 : 8, x: 0, y: configuration.isPressed ? 2 : 4)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Secondary Button Style
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .medium, design: .rounded))
            .foregroundColor(Color("SecondaryAccent"))
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color("SecondaryAccent").opacity(0.5), lineWidth: 1.5)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color("MutedBrown").opacity(0.5))
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}
