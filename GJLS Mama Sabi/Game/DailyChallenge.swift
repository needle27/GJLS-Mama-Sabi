//
//  DailyChallenge.swift
//  GJLS Mama Sabi
//

import Foundation

struct SeededRandom: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

enum DailyChallenge {
    static let target = 300
    static let doneDayKey = "catchGame.dailyDoneDay"

    static var dayKey: Int {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return (parts.year ?? 0) * 10000 + (parts.month ?? 0) * 100 + (parts.day ?? 0)
    }

    static var seed: UInt64 {
        UInt64(dayKey)
    }

    static var isDone: Bool {
        UserDefaults.standard.integer(forKey: doneDayKey) == dayKey
    }

    static func markDone() {
        UserDefaults.standard.set(dayKey, forKey: doneDayKey)
    }
}
