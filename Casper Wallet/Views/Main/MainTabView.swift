//
//  MainTabView.swift
//  CherryWallet – Dashboard, Receive, Send, Transactions, Settings
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var walletVM = WalletViewModel()
    @StateObject private var sendVM = SendViewModel()

    var body: some View {
        TabView {
            NavigationStack {
                DashboardView(walletVM: walletVM)
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            NavigationStack {
                if let w = walletVM.wallet {
                    ReceiveView(address: w.publicAddress)
                } else {
                    Text("No wallet")
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .tabItem {
                Label("Receive", systemImage: "arrow.down.circle.fill")
            }
            NavigationStack {
                SendView(sendVM: sendVM, walletVM: walletVM)
            }
            .tabItem {
                Label("Send", systemImage: "arrow.up.circle.fill")
            }
            NavigationStack {
                TransactionsView(walletVM: walletVM)
            }
            .tabItem {
                Label("Transactions", systemImage: "list.bullet")
            }
            NavigationStack {
                SettingsView(walletVM: walletVM)
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .tint(AppTheme.accentPurple)
        .onAppear {
            walletVM.startPolling()
        }
        .onDisappear {
            walletVM.stopPolling()
        }
    }
}
