//
//  CatchGame.swift
//  GJLS Mama Sabi
//

import Foundation
import Observation

enum FoodKind {
    case bakso, cilok, tahu, pisangGoreng, soup, tempe

    var isBad: Bool { self == .soup || self == .tempe }

    static func random<G: RandomNumberGenerator>(using generator: inout G) -> FoodKind {
        switch Int.random(in: 0..<100, using: &generator) {
        case ..<30: return .bakso
        case ..<50: return .cilok
        case ..<70: return .tahu
        case ..<85: return .pisangGoreng
        case ..<92: return .soup
        default: return .tempe
        }
    }
}

enum PowerKind: CaseIterable {
    case slow, shield, double

    var label: String {
        switch self {
        case .slow: return "Ahli Berkokok Dunia"
        case .shield: return "Ahli Duduk Dunia"
        case .double: return "Ahli Self Service"
        }
    }

    var duration: Double {
        switch self {
        case .slow: return 5
        case .shield: return 0
        case .double: return 10
        }
    }
}

enum ItemKind {
    case food(FoodKind)
    case power(PowerKind)
}

struct FallingItem: Identifiable {
    let id = UUID()
    let kind: ItemKind
    let x: Double
    var y: Double
}

struct ActiveEffect {
    let kind: PowerKind
    let fraction: Double
}

@Observable
final class CatchGame {
    enum Phase { case ready, titleCard, playing, quiz, over }

    static let titles = ["Bakso", "Tahu", "Cilok", "Pisang Goreng", "Gorengan", "Kerupuk"]
    static let bestScoreKey = "catchGame.bestScore"
    static let spawnsPerRound = 15
    static let quizEvery = 10
    static let quizBonus = 20
    static let powerChance = 8
    static let bannerDuration = 1.5
    static let bowlY = 0.9
    static let bowlHalfWidth = 0.2
    static let catchTop = 0.84
    static let missY = 0.95

    private(set) var phase: Phase = .ready
    private(set) var items: [FallingItem] = []
    private(set) var score = 0
    private(set) var lives = 3
    private(set) var bestScore = UserDefaults.standard.integer(forKey: CatchGame.bestScoreKey)
    private(set) var title = ""
    private(set) var bowlX = 0.5
    private(set) var catchCount = 0
    private(set) var combo = 0
    private(set) var shieldActive = false
    private(set) var slowTimeLeft = 0.0
    private(set) var doubleTimeLeft = 0.0
    private(set) var banner: String?
    private(set) var quiz: QuizQuestion?
    private(set) var quizOptions: [String] = []
    private(set) var quizChoice: String?
    var multiplier: Int { min(1 + combo / 5, 4) }

    var activeEffects: [ActiveEffect] {
        var effects: [ActiveEffect] = []
        if slowTimeLeft > 0 {
            effects.append(ActiveEffect(kind: .slow, fraction: slowTimeLeft / PowerKind.slow.duration))
        }
        if shieldActive {
            effects.append(ActiveEffect(kind: .shield, fraction: 1))
        }
        if doubleTimeLeft > 0 {
            effects.append(ActiveEffect(kind: .double, fraction: doubleTimeLeft / PowerKind.double.duration))
        }
        return effects
    }

    private(set) var isTodayDone = DailyChallenge.isDone
    private var rng = SeededRandom(seed: DailyChallenge.seed)
    private var quizDeck: [QuizQuestion] = []
    private var quizResultTime = 0.0
    private var cardTime = 0.0
    private var spawnTimer = 0.0
    private var spawnsInRound = 0
    private var round = 0
    private var bannerTime = 0.0
    private var lastTick: Date?

    func start() {
        score = 0
        lives = 3
        combo = 0
        items = []
        shieldActive = false
        slowTimeLeft = 0
        doubleTimeLeft = 0
        banner = nil
        round = 0
        quizDeck = QuizBank.all.shuffled()
        rng = SeededRandom(seed: DailyChallenge.seed)
        isTodayDone = DailyChallenge.isDone
        spawnTimer = 0
        lastTick = nil
        nextRound()
    }

    func moveBowl(to fraction: Double) {
        bowlX = min(max(fraction, Self.bowlHalfWidth), 1 - Self.bowlHalfWidth)
    }

    func answerQuiz(_ option: String) {
        guard phase == .quiz, quizChoice == nil, let quiz else { return }
        quizChoice = option
        if option == quiz.answer {
            score += Self.quizBonus
            checkDailyTarget()
            banner = "Benar, sedunia!"
            bannerTime = Self.bannerDuration
        } else {
            loseLife()
        }
        quizResultTime = Self.bannerDuration
    }

    func tick(_ now: Date) {
        let dt = lastTick.map { min(now.timeIntervalSince($0), 1.0 / 30.0) } ?? 0
        lastTick = now
        if bannerTime > 0 {
            bannerTime -= dt
            if bannerTime <= 0 { banner = nil }
        }

        switch phase {
        case .quiz:
            guard quizChoice != nil else { return }
            quizResultTime -= dt
            if quizResultTime <= 0 { nextRound() }
        case .titleCard, .playing:
            slowTimeLeft = max(0, slowTimeLeft - dt)
            doubleTimeLeft = max(0, doubleTimeLeft - dt)
            if phase == .titleCard {
                cardTime -= dt
                if cardTime <= 0 { phase = .playing }
            } else {
                spawnTimer += dt
                if spawnTimer >= spawnInterval {
                    spawnTimer = 0
                    spawn()
                }
            }
            guard phase == .titleCard || phase == .playing else { return }

            let baseSpeed = 0.38 + min(Double(score), 100) * 0.003
            let speed = baseSpeed * (slowTimeLeft > 0 ? 0.5 : 1)
            for index in items.indices {
                items[index].y += speed * dt
            }
            resolveItems()
        case .ready, .over:
            break
        }
    }

    private var spawnInterval: Double {
        max(0.6, 1.0 - Double(score) * 0.01)
    }

    private func spawn() {
        guard spawnsInRound < Self.spawnsPerRound else {
            nextRound()
            return
        }
        spawnsInRound += 1
        let powerRoll = Int.random(in: 0..<100, using: &rng)
        let kind: ItemKind
        if round > 1 && powerRoll < Self.powerChance {
            kind = .power(PowerKind.allCases.randomElement(using: &rng) ?? .slow)
        } else {
            kind = .food(FoodKind.random(using: &rng))
        }
        items.append(FallingItem(kind: kind, x: Double.random(in: 0.1...0.9, using: &rng), y: -0.05))
    }

    private func nextRound() {
        round += 1
        if round % Self.quizEvery == 0, let question = quizDeck.popLast() {
            startQuiz(question)
        } else {
            showTitleCard()
        }
    }

    private func showTitleCard() {
        title = Self.titles.randomElement() ?? "Bakso"
        cardTime = 1.8
        spawnsInRound = 0
        phase = .titleCard
    }

    private func startQuiz(_ question: QuizQuestion) {
        quiz = question
        quizOptions = ([question.answer] + question.wrong).shuffled()
        quizChoice = nil
        items = []
        phase = .quiz
    }

    private func resolveItems() {
        var remaining: [FallingItem] = []
        for item in items {
            guard phase != .over else { break }
            if item.y >= Self.catchTop && item.y <= Self.missY && abs(item.x - bowlX) <= Self.bowlHalfWidth {
                handleCatch(item.kind)
            } else if item.y > Self.missY {
                if case .food(let food) = item.kind, !food.isBad { missFood() }
            } else {
                remaining.append(item)
            }
        }
        items = phase == .over ? [] : remaining
    }

    private func handleCatch(_ kind: ItemKind) {
        switch kind {
        case .food(let food):
            if food.isBad {
                catchBad()
            } else {
                catchFood()
            }
        case .power(let power):
            activate(power)
        }
        catchCount += 1
    }

    private func catchFood() {
        GameSound.shared.play(.catchFood)
        combo += 1
        score += multiplier * (doubleTimeLeft > 0 ? 2 : 1)
        checkDailyTarget()
    }

    private func checkDailyTarget() {
        guard !isTodayDone, score >= DailyChallenge.target else { return }
        isTodayDone = true
        DailyChallenge.markDone()
    }

    private func catchBad() {
        GameSound.shared.play(.bad)
        combo = 0
        if shieldActive {
            shieldActive = false
        } else {
            loseLife()
        }
    }

    private func missFood() {
        GameSound.shared.play(.miss)
        combo = 0
        loseLife()
    }

    private func activate(_ power: PowerKind) {
        GameSound.shared.play(.power)
        switch power {
        case .slow: slowTimeLeft = PowerKind.slow.duration
        case .shield: shieldActive = true
        case .double: doubleTimeLeft = PowerKind.double.duration
        }
        banner = power.label
        bannerTime = Self.bannerDuration
    }

    private func loseLife() {
        guard phase != .over else { return }
        lives -= 1
        if lives <= 0 { endGame() }
    }

    private func endGame() {
        GameSound.shared.play(.gameOver)
        phase = .over
        shieldActive = false
        slowTimeLeft = 0
        doubleTimeLeft = 0
        banner = nil
        if score > bestScore {
            bestScore = score
            UserDefaults.standard.set(score, forKey: Self.bestScoreKey)
        }
    }
}
