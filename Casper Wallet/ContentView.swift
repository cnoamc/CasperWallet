//
//  ContentView.swift
//  CherryWallet – Root: onboarding, lock, or main
//

import SwiftUI

extension Notification.Name {
    static let userDidLogout = Notification.Name("userDidLogout")
}

struct ContentView: View {
    @State private var hasCompletedOnboarding = KeychainService.shared.hasCompletedOnboarding
    @State private var isUnlocked = false
    @State private var showLock = true

    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingContainerView(onComplete: {
                    hasCompletedOnboarding = true
                    showLock = true
                })
            } else if showLock && !isUnlocked {
                LockView(onUnlocked: {
                    isUnlocked = true
                })
            } else {
                MainTabView()
            }
        }
        .animation(.easeInOut(duration: 0.2), value: hasCompletedOnboarding)
        .animation(.easeInOut(duration: 0.2), value: isUnlocked)
        .onReceive(NotificationCenter.default.publisher(for: .userDidLogout)) { _ in
            hasCompletedOnboarding = false
            isUnlocked = false
            showLock = true
        }
    }
}

#Preview {
    ContentView()
}
