//
//  PickupsApp.swift
//  Pickups
//
//  Created by Kai on 10/30/25.
//

import SwiftUI
import BackgroundTasks
import FamilyControls

@main
struct PickupsApp: App {
    
    init() {
        // Register background task
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "com.rczz.pickups.refresh", using: nil) { task in
            PickupsApp.handleBackgroundRefreshStatic(task: task as! BGProcessingTask)
        }
        
        // Schedule initial background task
        Self.scheduleBackgroundRefreshStatic()
    }
    
    private static func scheduleBackgroundRefreshStatic() {
        let request = BGProcessingTaskRequest(identifier: "com.rczz.pickups.refresh")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60) // 15 minutes
        request.requiresNetworkConnectivity = false
        
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Could not schedule background refresh: \(error)")
        }
    }
    
    private static func handleBackgroundRefreshStatic(task: BGProcessingTask) {
        // Schedule the next refresh
        scheduleBackgroundRefreshStatic()
        
        // Perform the refresh
        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }
        
        Task {
            await ScreenTimeManager.shared.fetchPickupCount()
            task.setTaskCompleted(success: true)
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .task {
                    // Check authorization on launch
                    await checkAuthorizationAndStartMonitoring()
                }
        }
    }
    
    /// Checks FamilyControls authorization and starts monitoring if granted
    private func checkAuthorizationAndStartMonitoring() async {
        let authorizationCenter = AuthorizationCenter.shared
        
        switch authorizationCenter.authorizationStatus {
        case .approved:
            await ScreenTimeManager.shared.startMonitoring()
            await ScreenTimeManager.shared.fetchPickupCount()
        case .denied:
            break
        @unknown default:
            break
        }
    }
    
}
