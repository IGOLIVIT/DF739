//
//  JourneyProgressStore.swift
//  DF739
//

import Foundation
import SwiftUI
import Combine

class JourneyProgressStore: ObservableObject {
    @Published var totalFeathers: Int = 0
    @Published var totalLanterns: Int = 0
    @Published var totalCrossingsCompleted: Int = 0
    @Published var hasCompletedOnboarding: Bool = false
    
    // Best streaks for each mini-game (indices: 0=Night Lane Dash, 1=Lantern Path Memory, 2=Feather Flow Rhythm, 3=Nest Builder Puzzles)
    @Published var bestStreaks: [Int] = [0, 0, 0, 0]
    
    private let feathersKey = "totalFeathers"
    private let lanternsKey = "totalLanterns"
    private let crossingsKey = "totalCrossingsCompleted"
    private let onboardingKey = "hasCompletedOnboarding"
    private let bestStreaksKey = "bestStreaks"
    
    init() {
        loadFromUserDefaults()
    }
    
    func loadFromUserDefaults() {
        totalFeathers = UserDefaults.standard.integer(forKey: feathersKey)
        totalLanterns = UserDefaults.standard.integer(forKey: lanternsKey)
        totalCrossingsCompleted = UserDefaults.standard.integer(forKey: crossingsKey)
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
        
        if let streaksData = UserDefaults.standard.array(forKey: bestStreaksKey) as? [Int] {
            bestStreaks = streaksData
        }
    }
    
    func saveToUserDefaults() {
        UserDefaults.standard.set(totalFeathers, forKey: feathersKey)
        UserDefaults.standard.set(totalLanterns, forKey: lanternsKey)
        UserDefaults.standard.set(totalCrossingsCompleted, forKey: crossingsKey)
        UserDefaults.standard.set(hasCompletedOnboarding, forKey: onboardingKey)
        UserDefaults.standard.set(bestStreaks, forKey: bestStreaksKey)
    }
    
    func addFeathers(_ count: Int) {
        totalFeathers += count
        saveToUserDefaults()
    }
    
    func addLanterns(_ count: Int) {
        totalLanterns += count
        saveToUserDefaults()
    }
    
    func addCrossing() {
        totalCrossingsCompleted += 1
        saveToUserDefaults()
    }
    
    func updateBestStreak(gameIndex: Int, newStreak: Int) {
        if gameIndex >= 0 && gameIndex < bestStreaks.count {
            if newStreak > bestStreaks[gameIndex] {
                bestStreaks[gameIndex] = newStreak
                saveToUserDefaults()
            }
        }
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        saveToUserDefaults()
    }
    
    func resetAllProgress() {
        totalFeathers = 0
        totalLanterns = 0
        totalCrossingsCompleted = 0
        bestStreaks = [0, 0, 0, 0]
        saveToUserDefaults()
    }
}

