//
//  ContentView.swift
//  Pickups
//
//  Created by Kai on 10/30/25.
//

import SwiftUI
import FamilyControls

struct ContentView: View {
    @State private var pickupCount: Int = 0
    @State private var authorizationStatus: AuthorizationStatus = .notDetermined
    @AppStorage("dailyPickupGoal") private var dailyGoal: Int = 100
    
    private let authorizationCenter = AuthorizationCenter.shared
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Title
                Text("Pickups")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top, 40)
                
                // App logo placeholder (add an image named "AppLogo" in Assets)
                Image("AppLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .opacity(0.9)
                    .accessibilityLabel("App Logo")
                
                Spacer()
                
                // Live count display
                VStack(spacing: 8) {
                    Text("\(pickupCount)")
                        .font(.system(size: 72, weight: .bold))
                        .foregroundStyle(.primary)
                    
                    Text("pickups today")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }

                // Daily goal progress
                VStack(spacing: 12) {
                    ProgressView(value: min(Double(pickupCount), Double(max(dailyGoal, 1))) / Double(max(dailyGoal, 1))) {
                        Text("Daily Goal")
                    } currentValueLabel: {
                        Text("\(min(pickupCount, dailyGoal)) / \(dailyGoal)")
                    }
                    .tint(.accentColor)
                    .padding(.horizontal, 24)

                    // Goal reached message
                    if pickupCount >= dailyGoal {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.seal.fill").foregroundColor(.green)
                            Text("Goal reached for today!")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    // Goal control
                    HStack {
                        Text("Set goal")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Stepper(value: $dailyGoal, in: 10...2000, step: 10) {
                            Text("\(dailyGoal)")
                        }
                        .labelsHidden()
                    }
                    .padding(.horizontal, 24)
                }
                
                // Debug: manual refresh button
                #if DEBUG
                Button(action: {
                    Task {
                        await ScreenTimeManager.shared.fetchPickupCount()
                        await MainActor.run {
                            loadPickupCount()
                        }
                    }
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.clockwise")
                        Text("Refresh Now")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }
                .buttonStyle(.bordered)
                .padding(.horizontal, 32)
                #endif
                
                Spacer()
                
                // Permission button
                if authorizationStatus != .approved {
                    Button(action: {
                        requestAuthorization()
                    }) {
                        Text("Grant Permission")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 32)
                } else {
                    VStack(spacing: 12) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Permission Granted")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal, 32)
                }
                
                // Privacy note
                VStack(spacing: 4) {
                    Image(systemName: "lock.shield.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("No data leaves your device.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.bottom, 40)
            }
            .onAppear {
                updateAuthorizationStatus()
                loadPickupCount()
                startPeriodicUpdates()
            }
            .onChange(of: authorizationStatus) { newValue in
                if newValue == .approved {
                    Task {
                        await ScreenTimeManager.shared.startMonitoring()
                        await ScreenTimeManager.shared.fetchPickupCount()
                        loadPickupCount()
                    }
                }
            }
        }
    }
    
    /// Updates the authorization status from AuthorizationCenter
    private func updateAuthorizationStatus() {
        authorizationStatus = authorizationCenter.authorizationStatus
    }
    
    /// Requests FamilyControls authorization
    private func requestAuthorization() {
        Task {
            do {
                try await authorizationCenter.requestAuthorization(for: .individual)
                await MainActor.run {
                    updateAuthorizationStatus()
                }
            } catch {
                print("Authorization error: \(error.localizedDescription)")
            }
        }
    }
    
    /// Loads the current pickup count from UserDefaults
    private func loadPickupCount() {
        pickupCount = ScreenTimeManager.shared.getCurrentCount()
    }
    
    /// Starts periodic updates to refresh the pickup count
    private func startPeriodicUpdates() {
        // Refresh every 30 seconds when app is in foreground
        Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { _ in
            Task {
                await ScreenTimeManager.shared.fetchPickupCount()
                await MainActor.run {
                    loadPickupCount()
                }
            }
        }
        
        // Initial refresh
        Task {
            await ScreenTimeManager.shared.fetchPickupCount()
            await MainActor.run {
                loadPickupCount()
            }
        }
    }
}

#Preview {
    ContentView()
}
