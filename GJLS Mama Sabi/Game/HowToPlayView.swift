//
//  HowToPlayView.swift
//  GJLS Mama Sabi
//

import SwiftUI

struct HowToPlayView: View {
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .leading) {
                HStack(spacing: 12) {
                    Image(systemName: "sparkle")
                        .foregroundStyle(CatchPalette.yellow)
                    Text("Cara main")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundStyle(CatchPalette.cream)
                        .bannerOutline()
                    Image(systemName: "sparkle")
                        .foregroundStyle(CatchPalette.yellow)
                }
                .frame(maxWidth: .infinity)

                Button(action: onClose) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
                .glassEffect(.regular, in: .circle)
            }
            .padding(.top, 12)

            Spacer()

            VStack(alignment: .leading, spacing: 22) {
                HowToRow(title: "Geser mangkuk", text: "Geser jarimu kiri dan kanan untuk menangkap makanan") {
                    ZStack {
                        BowlView(width: 46)
                            .offset(y: 8)
                        Image(systemName: "arrow.left.and.right")
                            .font(.system(size: 18, weight: .black))
                            .foregroundStyle(CatchPalette.teal)
                            .offset(y: -20)
                    }
                }
                HowToRow(title: "Tangkap makanan", text: "Setiap tangkapan menambah poin, beruntun naik sampai combo x4") {
                    FoodView(kind: .bakso, size: 52)
                }
                HowToRow(title: "Hindari yang buruk", text: "Sup dan tempe gosong mengurangi satu nyawa") {
                    FoodView(kind: .tempe, size: 50)
                }
                HowToRow(title: "Tiga nyawa", text: "Makanan yang terlewat juga mengurangi satu nyawa") {
                    HStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .foregroundStyle(CatchPalette.red)
                        Image(systemName: "heart.fill")
                            .foregroundStyle(CatchPalette.red)
                        Image(systemName: "heart.fill")
                            .foregroundStyle(.gray.opacity(0.5))
                    }
                    .font(.system(size: 18, weight: .black))
                }
                HowToRow(title: "Power-up absurd", text: "Label seperti Ahli Duduk Dunia memberi kekuatan sebentar") {
                    PowerView(kind: .double, size: 50)
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(CatchPalette.yellow)
                    Image(systemName: "questionmark")
                        .font(.system(size: 20, weight: .black))
                        .foregroundStyle(CatchPalette.teal)
                }
                .frame(width: 44, height: 44)
                Text("Setiap 10 ronde ada Kuis Mama Sabi")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(CatchPalette.cream)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassEffect(.regular, in: .rect(cornerRadius: 24))
            .padding(.horizontal, 24)

            Spacer()

            Button("Mengerti", action: onClose)
                .buttonStyle(CatchButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(CatchPalette.teal.ignoresSafeArea())
    }
}

struct HowToRow<Icon: View>: View {
    let title: String
    let text: String
    @ViewBuilder let icon: Icon

    var body: some View {
        HStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(CatchPalette.yellow)
                icon
            }
            .frame(width: 84, height: 84)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(CatchPalette.cream)
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
    }
}
