//
//  GameShapes.swift
//  GJLS Mama Sabi
//

import SwiftUI

enum CatchPalette {
    static let teal = Color(red: 0.05, green: 0.27, blue: 0.27)
    static let orange = Color(red: 0.98, green: 0.52, blue: 0.13)
    static let yellow = Color(red: 1.0, green: 0.80, blue: 0.12)
    static let cream = Color(red: 0.98, green: 0.95, blue: 0.88)
    static let red = Color(red: 0.86, green: 0.22, blue: 0.16)
}

struct Starburst: Shape {
    var points = 14
    var innerRatio: CGFloat = 0.8

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2
        let inner = outer * innerRatio
        for index in 0..<(points * 2) {
            let radius = index.isMultiple(of: 2) ? outer : inner
            let angle = Double(index) * .pi / Double(points) - .pi / 2
            let point = CGPoint(
                x: center.x + radius * CGFloat(cos(angle)),
                y: center.y + radius * CGFloat(sin(angle))
            )
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

struct BowlShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.minY),
            control1: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 4 / 3),
            control2: CGPoint(x: rect.minX, y: rect.minY + rect.height * 4 / 3)
        )
        path.closeSubpath()
        return path
    }
}

struct BowlView: View {
    let width: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(CatchPalette.red)
                .frame(height: width * 0.04)
            BowlShape()
                .fill(CatchPalette.cream)
                .frame(height: width * 0.42)
        }
        .frame(width: width)
    }
}

struct FoodView: View {
    let kind: FoodKind
    var size: CGFloat = 56

    var body: some View {
        ZStack {
            switch kind {
            case .bakso:
                Circle()
                    .fill(Color(red: 0.62, green: 0.42, blue: 0.26))
                Circle()
                    .fill(Color(red: 0.76, green: 0.58, blue: 0.40))
                    .padding(size * 0.22)
            case .cilok:
                Circle()
                    .fill(Color(red: 0.97, green: 0.94, blue: 0.86))
                Circle()
                    .fill(Color(red: 0.25, green: 0.62, blue: 0.25))
                    .frame(width: size * 0.12, height: size * 0.12)
                    .offset(x: -size * 0.15, y: size * 0.1)
                Circle()
                    .fill(Color(red: 0.25, green: 0.62, blue: 0.25))
                    .frame(width: size * 0.12, height: size * 0.12)
                    .offset(x: size * 0.12, y: -size * 0.14)
            case .tahu:
                RoundedRectangle(cornerRadius: size * 0.1)
                    .fill(Color(red: 0.93, green: 0.72, blue: 0.34))
                    .frame(width: size * 0.85, height: size * 0.85)
                    .rotationEffect(.degrees(12))
            case .pisangGoreng:
                Capsule()
                    .fill(Color(red: 0.84, green: 0.50, blue: 0.16))
                    .frame(width: size, height: size * 0.5)
                    .rotationEffect(.degrees(-25))
            case .soup:
                Ellipse()
                    .fill(Color(red: 0.55, green: 0.30, blue: 0.14))
                    .frame(width: size, height: size * 0.6)
            case .tempe:
                RoundedRectangle(cornerRadius: size * 0.08)
                    .fill(Color(red: 0.38, green: 0.23, blue: 0.10))
                    .frame(width: size * 0.95, height: size * 0.7)
                    .rotationEffect(.degrees(-6))
            }
            if kind.isBad {
                Image(systemName: "xmark")
                    .font(.system(size: size * 0.5, weight: .black))
                    .foregroundStyle(CatchPalette.red)
                    .shadow(color: CatchPalette.red.opacity(0.8), radius: 8)
            }
        }
        .frame(width: size, height: size)
    }
}

extension View {
    func bannerOutline() -> some View {
        self
            .shadow(color: CatchPalette.teal, radius: 0, x: 2, y: 3)
            .shadow(color: CatchPalette.teal, radius: 0, x: -2, y: 3)
    }
}


extension PowerKind {
    var symbol: String {
        switch self {
        case .slow: return "tortoise.fill"
        case .shield: return "shield.fill"
        case .double: return "bolt.fill"
        }
    }
}

struct PowerView: View {
    let kind: PowerKind
    var size: CGFloat = 56

    var body: some View {
        Circle()
            .fill(CatchPalette.yellow)
            .overlay(Circle().stroke(.white, lineWidth: 3))
            .shadow(color: CatchPalette.yellow.opacity(0.8), radius: 10)
            .overlay(
                Image(systemName: kind.symbol)
                    .font(.system(size: size * 0.45, weight: .black))
                    .foregroundStyle(CatchPalette.teal)
            )
            .frame(width: size, height: size)
    }
}

struct ItemView: View {
    let kind: ItemKind

    var body: some View {
        switch kind {
        case .food(let food):
            FoodView(kind: food)
        case .power(let power):
            PowerView(kind: power)
        }
    }
}
