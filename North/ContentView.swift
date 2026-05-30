//
//  ContentView.swift
//  North
//
//  Created by Work on 5/30/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Stars", systemImage: "sparkle") {
                StarsView()
            }
            Tab("Meditation", systemImage: "leaf.fill") {
                MeditationView()
            }
            Tab("Profile", systemImage: "person.crop.circle") {
                ProfileView()
            }
        }
    }
}

struct StarsView: View {
    @State private var starCount: Int = 4
    @State private var selectedIndex: Int? = nil
    @Environment(\.colorScheme) private var colorScheme

    private var starColor: Color {
        colorScheme == .dark
            ? Color(red: 0.92, green: 0.86, blue: 0.70)  // beige
            : Color(red: 0.18, green: 0.28, blue: 0.55)  // lighter navy
    }

    var body: some View {
        TimelineView(.animation) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            VStack(spacing: 0) {
                starRow(showAtEven: false, time: time)
                starRow(showAtEven: true, time: time)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .safeAreaInset(edge: .bottom) {
            Picker("Number of stars", selection: $starCount) {
                ForEach(3...6, id: \.self) { count in
                    Text("\(count)").tag(count)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
        .onChange(of: starCount) { _, _ in
            selectedIndex = nil
        }
    }

    private func starRow(showAtEven: Bool, time: Double) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<starCount, id: \.self) { col in
                if col.isMultiple(of: 2) == showAtEven {
                    star(index: col, time: time)
                        .frame(maxWidth: .infinity)
                } else {
                    Color.clear.frame(maxWidth: .infinity)
                }
            }
        }
        .frame(height: 48)
    }

    private func star(index: Int, time: Double) -> some View {
        let selected = selectedIndex == index
        let othersDimmed = selectedIndex != nil && !selected

        // Per-star unique seeds so no two stars share frequency/phase
        let s = Double(index)
        let freqA = 0.55 + s * 0.13
        let freqB = 0.47 + s * 0.17
        let freqG = 0.83 + s * 0.11
        let phaseA = s * 1.7
        let phaseB = s * 2.3
        let phaseG = s * 0.9

        // Floating motion: two waves at different frequencies + phases per axis.
        // Result is a Lissajous-ish wander that never traces a straight line.
        let floatX = sin(time * freqA + phaseA) * 1.8
                   + cos(time * freqB * 0.6 + phaseB) * 0.7
        let floatY = cos(time * freqB + phaseB) * 1.6
                   + sin(time * freqA * 0.55 + phaseA) * 0.6

        // Glow pulse on yet another frequency so it doesn't sync with motion
        let basePulse = 0.85 + 0.15 * sin(time * freqG + phaseG)

        // Selection-driven values (animated via withAnimation in onTapGesture)
        let glowMult: Double = selected ? 1.0 : (othersDimmed ? 0.2 : basePulse)
        let scale: CGFloat = selected ? 1.4 : (othersDimmed ? 0.85 : 1.0)
        let r1: CGFloat = selected ? 16 : 6
        let r2: CGFloat = selected ? 32 : 14
        let r3: CGFloat = selected ? 56 : 24

        let spotlight = spotlightOffset(for: index)

        return Image(systemName: "sparkle")
            .font(.system(size: 44))
            .foregroundStyle(starColor)
            .shadow(color: starColor.opacity(0.9 * glowMult), radius: r1)
            .shadow(color: starColor.opacity(0.6 * glowMult), radius: r2)
            .shadow(color: starColor.opacity(0.4 * glowMult), radius: r3)
            .scaleEffect(scale)
            .offset(x: CGFloat(floatX) + spotlight.width,
                    y: CGFloat(floatY) + spotlight.height)
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.7)) {
                    selectedIndex = selected ? nil : index
                }
            }
    }

    private func spotlightOffset(for index: Int) -> CGSize {
        guard let selected = selectedIndex, selected != index else {
            return .zero
        }

        // Approximate visual layout coordinates so the push direction matches
        // how the stars actually sit on screen.
        let rowWidth: Double = 300
        let rowGap: Double = 48

        let myX = (Double(index) + 0.5) / Double(starCount) * rowWidth
        let myY: Double = (index.isMultiple(of: 2) ? 1.0 : 0.0) * rowGap
        let selX = (Double(selected) + 0.5) / Double(starCount) * rowWidth
        let selY: Double = (selected.isMultiple(of: 2) ? 1.0 : 0.0) * rowGap

        let dx = myX - selX
        let dy = myY - selY
        let length = sqrt(dx * dx + dy * dy)
        guard length > 0 else { return .zero }

        let pushDistance: CGFloat = 16
        return CGSize(width: CGFloat(dx / length) * pushDistance,
                      height: CGFloat(dy / length) * pushDistance)
    }
}

struct MeditationView: View {
    var body: some View {
        Text("Meditation")
    }
}

struct ProfileView: View {
    var body: some View {
        Text("Profile")
    }
}

#Preview {
    ContentView()
}
