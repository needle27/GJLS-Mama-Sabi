//
//  CatchGameView.swift
//  GJLS Mama Sabi
//

import SwiftUI

extension Int {
    var grouped: String {
        formatted(.number.locale(Locale(identifier: "id_ID")))
    }
}

struct CatchGameView: View {
    @State private var game = CatchGame()
    @State private var showingHowTo = false

    var body: some View {
        ZStack {
            CatchPalette.teal.ignoresSafeArea()
            switch game.phase {
            case .ready:
                StartScreen(game: game) { showingHowTo = true }
            case .titleCard, .playing, .quiz, .over:
                PlayField(game: game)
            }
            if showingHowTo {
                HowToPlayView { showingHowTo = false }
                    .transition(.opacity)
            }
        }
        .animation(.smooth, value: game.phase)
        .animation(.smooth, value: showingHowTo)
        .animation(.snappy, value: game.banner)
        .onReceive(Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()) { now in
            game.tick(now)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: game.catchCount)
    }
}

struct StartScreen: View {
    let game: CatchGame
    let onHowTo: () -> Void
    private let sound = GameSound.shared

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button {
                    sound.isOn.toggle()
                } label: {
                    Image(systemName: sound.isOn ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
                .glassEffect(.regular, in: .circle)
            }
            Spacer()
            TitleBanner(top: "Ahli", middle: "Bakso", bottom: "Sedunia", size: 42)
            Text("Tangkap makanan, jangan sampai tumpah")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white.opacity(0.7))
                .padding(.top, 8)
            Spacer()
            BowlView(width: 240)
                .shadow(color: CatchPalette.yellow.opacity(0.3), radius: 24, y: 10)
            Spacer()
            HStack(spacing: 8) {
                Text("Target hari ini: \(DailyChallenge.target)")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(CatchPalette.yellow)
                if game.isTodayDone {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.title3)
                        .foregroundStyle(CatchPalette.yellow)
                        .transition(.scale)
                }
            }
            .padding(.bottom, 16)
            Button("Main") { game.start() }
                .buttonStyle(CatchButtonStyle())
            Button("Cara main", action: onHowTo)
                .buttonStyle(CatchGlassButtonStyle())
                .padding(.top, 12)
            Text("Skor terbaik: \(game.bestScore.grouped)")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white.opacity(0.6))
                .padding(.top, 16)
        }
        .padding(24)
    }
}

struct PlayField: View {
    let game: CatchGame

    var body: some View {
        ZStack {
            GeometryReader { geo in
                ZStack {
                    ForEach(game.items) { item in
                        ItemView(kind: item.kind)
                            .position(x: item.x * geo.size.width, y: item.y * geo.size.height)
                    }
                    BowlView(width: geo.size.width * CatchGame.bowlHalfWidth * 2)
                        .shadow(color: CatchPalette.yellow.opacity(0.35), radius: 24, y: 8)
                        .position(x: game.bowlX * geo.size.width, y: CatchGame.bowlY * geo.size.height)
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            game.moveBowl(to: value.location.x / geo.size.width)
                        }
                )
            }

            VStack {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 8) {
                        ScoreBadge(score: game.score)
                        ComboPill(multiplier: game.multiplier)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 8) {
                        LivesBadge(lives: game.lives)
                        ForEach(game.activeEffects, id: \.kind) { effect in
                            EffectRing(effect: effect)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                Spacer()
            }
            .allowsHitTesting(false)

            if game.phase == .titleCard {
                TitleBanner(top: "Ahli", middle: game.title, bottom: "Dunia", size: 30)
                    .allowsHitTesting(false)
                    .transition(.scale.combined(with: .opacity))
            }

            if game.phase == .quiz {
                QuizCard(game: game)
                    .transition(.scale.combined(with: .opacity))
            }

            if let text = game.banner {
                PowerBanner(label: text)
                    .allowsHitTesting(false)
                    .transition(.scale.combined(with: .opacity))
            }

            if game.phase == .over {
                GameOverCard(game: game)
                    .transition(.scale.combined(with: .opacity))
            }
        }
    }
}

struct TitleBanner: View {
    let top: String
    let middle: String
    let bottom: String
    let size: CGFloat

    var body: some View {
        ZStack {
            Starburst()
                .fill(CatchPalette.yellow)
                .frame(width: 300, height: 300)
            VStack(spacing: -size * 0.1) {
                Text(top)
                    .font(.system(size: size, weight: .black, design: .rounded))
                    .foregroundStyle(CatchPalette.cream)
                Text(middle)
                    .font(.system(size: size * 1.4, weight: .black, design: .rounded))
                    .foregroundStyle(CatchPalette.orange)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                Text(bottom)
                    .font(.system(size: size, weight: .black, design: .rounded))
                    .foregroundStyle(CatchPalette.cream)
            }
            .frame(width: 230)
            .bannerOutline()
        }
    }
}

struct ScoreBadge: View {
    let score: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Skor")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.7))
            Text("\(score)")
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundStyle(CatchPalette.yellow)
                .contentTransition(.numericText())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .glassEffect(.regular, in: .rect(cornerRadius: 20))
    }
}

struct ComboPill: View {
    let multiplier: Int

    var body: some View {
        Text("Combo x\(multiplier)")
            .font(.system(size: 14, weight: .black, design: .rounded))
            .foregroundStyle(CatchPalette.teal)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(CatchPalette.yellow, in: .capsule)
            .opacity(multiplier > 1 ? 1 : 0)
            .animation(.snappy, value: multiplier)
            .keyframeAnimator(initialValue: 1.0, trigger: multiplier) { content, scale in
                content.scaleEffect(scale)
            } keyframes: { _ in
                KeyframeTrack {
                    CubicKeyframe(1.3, duration: 0.15)
                    CubicKeyframe(1.0, duration: 0.25)
                }
            }
    }
}

struct LivesBadge: View {
    let lives: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { index in
                BowlView(width: 30)
                    .opacity(index < lives ? 1 : 0.25)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .glassEffect(.regular, in: .capsule)
    }
}

struct PowerBanner: View {
    let label: String

    var body: some View {
        ZStack {
            Starburst()
                .fill(CatchPalette.yellow)
                .frame(width: 280, height: 280)
            Text(label)
                .font(.system(size: 26, weight: .black, design: .rounded))
                .foregroundStyle(CatchPalette.orange)
                .multilineTextAlignment(.center)
                .frame(width: 170)
                .bannerOutline()
        }
    }
}

struct EffectRing: View {
    let effect: ActiveEffect

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.2), lineWidth: 5)
            Circle()
                .trim(from: 0, to: effect.fraction)
                .stroke(CatchPalette.yellow, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Image(systemName: effect.kind.symbol)
                .font(.system(size: 14, weight: .black))
                .foregroundStyle(.white)
        }
        .frame(width: 40, height: 40)
    }
}

struct GameOverCard: View {
    let game: CatchGame

    var body: some View {
        VStack(spacing: 14) {
            Text("Tumpah!")
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundStyle(CatchPalette.yellow)
            Text("Skor \(game.score)")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(CatchPalette.cream)
            Text("Skor terbaik: \(game.bestScore.grouped)")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white.opacity(0.6))
            Button("Main lagi") { game.start() }
                .buttonStyle(CatchButtonStyle())
                .padding(.top, 10)
        }
        .padding(28)
        .frame(width: 300)
        .glassEffect(.regular, in: .rect(cornerRadius: 32))
    }
}

struct CatchButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 22, weight: .bold, design: .rounded))
            .foregroundStyle(CatchPalette.teal)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(.white, in: .capsule)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}


struct QuizCard: View {
    let game: CatchGame

    var body: some View {
        VStack(spacing: 16) {
            Text("Kuis Mama Sabi")
                .font(.system(size: 26, weight: .black, design: .rounded))
                .foregroundStyle(CatchPalette.yellow)
            Text(game.quiz?.question ?? "")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(CatchPalette.cream)
                .multilineTextAlignment(.center)
            ForEach(game.quizOptions, id: \.self) { option in
                Button(option) { game.answerQuiz(option) }
                    .buttonStyle(QuizOptionStyle(state: optionState(option)))
                    .disabled(game.quizChoice != nil)
            }
        }
        .padding(24)
        .frame(width: 320)
        .glassEffect(.regular, in: .rect(cornerRadius: 32))
    }

    private func optionState(_ option: String) -> QuizOptionStyle.State {
        guard let choice = game.quizChoice, let answer = game.quiz?.answer else { return .idle }
        if option == answer { return .correct }
        if option == choice { return .wrong }
        return .idle
    }
}

struct QuizOptionStyle: ButtonStyle {
    enum State { case idle, correct, wrong }

    let state: State

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(state == .wrong ? .white : CatchPalette.teal)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 54)
            .background(background, in: .capsule)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
            .animation(.snappy, value: state)
    }

    private var background: Color {
        switch state {
        case .idle: return .white
        case .correct: return CatchPalette.yellow
        case .wrong: return CatchPalette.red
        }
    }
}


struct CatchGlassButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 22, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .glassEffect(.regular, in: .capsule)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}
