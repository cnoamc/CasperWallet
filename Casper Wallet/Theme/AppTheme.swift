//
//  AppTheme.swift
//  CherryWallet – Phantom-inspired premium dark UI
//

import SwiftUI

enum AppTheme {
    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.06, green: 0.05, blue: 0.12),
            Color(red: 0.08, green: 0.06, blue: 0.18)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardBackground = Color(white: 0.12, opacity: 0.6)
    static let cardBorder = Color.white.opacity(0.08)
    static let accentPurple = Color(red: 0.55, green: 0.35, blue: 1.0)
    static let accentGlow = Color(red: 0.55, green: 0.35, blue: 1.0).opacity(0.4)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.7)
    static let textTertiary = Color.white.opacity(0.5)
    static let separator = Color.white.opacity(0.1)
}

struct GlassCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    var body: some View {
        content
            .padding()
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppTheme.cardBorder, lineWidth: 1))
    }
}
