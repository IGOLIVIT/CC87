import SwiftUI
import Combine

class GameManager: ObservableObject {
    @Published var totalFocusSparks: Int = 0
    @Published var bestReactionStreak: Int = 0
    @Published var longestMemoryChain: Int = 0
    
    // Singleton instance
    static let shared = GameManager()
    
    private init() {
        loadStats()
    }
    
    func addFocusSparks(_ amount: Int) {
        totalFocusSparks += amount
        saveStats()
    }
    
    func updateBestReactionStreak(_ streak: Int) {
        if streak > bestReactionStreak {
            bestReactionStreak = streak
            saveStats()
        }
    }
    
    func updateLongestMemoryChain(_ chain: Int) {
        if chain > longestMemoryChain {
            longestMemoryChain = chain
            saveStats()
        }
    }
    
    func resetProgress() {
        totalFocusSparks = 0
        bestReactionStreak = 0
        longestMemoryChain = 0
        saveStats()
    }
    
    private func saveStats() {
        UserDefaults.standard.set(totalFocusSparks, forKey: "totalFocusSparks")
        UserDefaults.standard.set(bestReactionStreak, forKey: "bestReactionStreak")
        UserDefaults.standard.set(longestMemoryChain, forKey: "longestMemoryChain")
    }
    
    private func loadStats() {
        totalFocusSparks = UserDefaults.standard.integer(forKey: "totalFocusSparks")
        bestReactionStreak = UserDefaults.standard.integer(forKey: "bestReactionStreak")
        longestMemoryChain = UserDefaults.standard.integer(forKey: "longestMemoryChain")
    }
}

