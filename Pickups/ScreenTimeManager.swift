//
//  ScreenTimeManager.swift
//  Pickups
//
//  Created by Kai on 10/30/25.
//

import Foundation
import FamilyControls
import DeviceActivity
import ManagedSettings
import WidgetKit

/// Singleton manager for handling ScreenTime API interactions
/// Fetches device pickup (unlock) counts and stores them in App Group UserDefaults
final class ScreenTimeManager {
    static let shared = ScreenTimeManager()
    
    /// App Group identifier for sharing data between app and widget
    private let appGroupID = "group.com.rczz.pickups"
    
    /// UserDefaults key for storing today's pickup count
    private let pickupCountKey = "todayPickups"
    
    /// UserDefaults key for storing last reset date
    private let lastResetDateKey = "lastResetDate"
    
    private var userDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }
    
    private init() {
        // Check if we need to reset the count at midnight
        resetIfNeeded()
    }
    
    /// Fetches the total number of device pickups (unlocks) today
    /// Writes the count to App Group UserDefaults and reloads widget timelines
    /// 
    /// Note: To automatically track pickups, a DeviceActivityMonitorExtension target
    /// must be created with a DeviceActivityMonitor subclass that calls incrementPickupCount()
    /// when device activity events occur. This method maintains the stored count.
    func fetchPickupCount() async {
        // Check if we need to reset at midnight
        resetIfNeeded()
        
        // The actual pickup count is maintained by DeviceActivityMonitor
        // calling incrementPickupCount() when pickups occur.
        // This method ensures the stored count is current and widgets are updated.
        let currentCount = getCurrentCount()
        
        // Store the count (ensure it's persisted)
        if let defaults = userDefaults {
            defaults.set(currentCount, forKey: pickupCountKey)
            defaults.synchronize()
        }
        
        // Reload widget timelines to show updated count
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    /// Gets the current pickup count from UserDefaults
    func getCurrentCount() -> Int {
        guard let defaults = userDefaults else { return 0 }
        return defaults.integer(forKey: pickupCountKey)
    }
    
    /// Increments the pickup count (called by DeviceActivityMonitor)
    func incrementPickupCount() {
        guard let defaults = userDefaults else { return }
        let current = defaults.integer(forKey: pickupCountKey)
        defaults.set(current + 1, forKey: pickupCountKey)
        defaults.synchronize()
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    /// Resets the count if a new day has started
    func resetIfNeeded() {
        guard let defaults = userDefaults else { return }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let lastResetDate = defaults.object(forKey: lastResetDateKey) as? Date {
            let lastReset = calendar.startOfDay(for: lastResetDate)
            if lastReset < today {
                // New day - reset count
                defaults.set(0, forKey: pickupCountKey)
                defaults.set(today, forKey: lastResetDateKey)
                defaults.synchronize()
                WidgetCenter.shared.reloadAllTimelines()
            }
        } else {
            // First time - initialize
            defaults.set(0, forKey: pickupCountKey)
            defaults.set(today, forKey: lastResetDateKey)
            defaults.synchronize()
        }
    }
    
    /// Starts the DeviceActivityMonitor for daily tracking
    func startMonitoring() async {
        do {
            let center = DeviceActivityCenter()
            let schedule = DeviceActivitySchedule(
                intervalStart: DateComponents(hour: 0, minute: 0),
                intervalEnd: DateComponents(hour: 23, minute: 59),
                repeats: true,
                warningTime: nil
            )
            let activityName = DeviceActivityName("com.rczz.pickups.daily")
            
            try center.startMonitoring(activityName, during: schedule)
        } catch {
            print("Error starting device activity monitoring: \(error.localizedDescription)")
        }
    }
}

