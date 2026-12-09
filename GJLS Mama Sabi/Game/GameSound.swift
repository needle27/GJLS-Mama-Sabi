//
//  GameSound.swift
//  GJLS Mama Sabi
//

import AVFoundation
import Foundation
import Observation

enum GameSoundEffect: CaseIterable {
    case catchFood, miss, bad, power, gameOver

    var notes: [(frequency: Double, duration: Double)] {
        switch self {
        case .catchFood: return [(880, 0.05), (1320, 0.07)]
        case .miss: return [(330, 0.12), (220, 0.2)]
        case .bad: return [(150, 0.25)]
        case .power: return [(523, 0.08), (659, 0.08), (784, 0.12), (1047, 0.2)]
        case .gameOver: return [(392, 0.25), (330, 0.25), (262, 0.5)]
        }
    }
}

@Observable
final class GameSound {
    static let shared = GameSound()
    static let enabledKey = "catchGame.soundOn"
    private static let sampleRate = 22050.0

    var isOn: Bool {
        didSet { UserDefaults.standard.set(isOn, forKey: Self.enabledKey) }
    }

    private var players: [GameSoundEffect: AVAudioPlayer] = [:]

    private init() {
        isOn = UserDefaults.standard.object(forKey: Self.enabledKey) as? Bool ?? true
        // The ambient category follows the iPhone's silent switch.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        for effect in GameSoundEffect.allCases {
            let player = try? AVAudioPlayer(data: Self.wav(for: effect))
            player?.prepareToPlay()
            players[effect] = player
        }
    }

    func play(_ effect: GameSoundEffect) {
        guard isOn, let player = players[effect] else { return }
        player.currentTime = 0
        player.play()
    }

    private static func wav(for effect: GameSoundEffect) -> Data {
        var samples: [Int16] = []
        for note in effect.notes {
            let count = Int(note.duration * sampleRate)
            for index in 0..<count {
                let time = Double(index) / sampleRate
                let attack = min(1, Double(index) / (0.005 * sampleRate))
                let release = 1 - Double(index) / Double(count)
                let value = sin(2 * .pi * note.frequency * time) * attack * release * 0.35
                samples.append(Int16(value * Double(Int16.max)))
            }
        }
        return wavData(samples: samples)
    }

    private static func wavData(samples: [Int16]) -> Data {
        var data = Data()
        func append<T: FixedWidthInteger>(_ value: T) {
            withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
        }
        let dataSize = samples.count * 2
        data.append(contentsOf: Array("RIFF".utf8))
        append(UInt32(36 + dataSize))
        data.append(contentsOf: Array("WAVEfmt ".utf8))
        append(UInt32(16))
        append(UInt16(1))
        append(UInt16(1))
        append(UInt32(sampleRate))
        append(UInt32(sampleRate * 2))
        append(UInt16(2))
        append(UInt16(16))
        data.append(contentsOf: Array("data".utf8))
        append(UInt32(dataSize))
        for sample in samples {
            append(sample)
        }
        return data
    }
}
