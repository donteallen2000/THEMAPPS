import SwiftUI

// MARK: - Model

struct AppItem: Identifiable {
    let id: String
    let colors: [Color]
    let symbol: String
    var ring: Bool = false
    var badge: Bool = false
}

private let grid: [[AppItem]] = [
    [
        AppItem(id: "chat", colors: [Color(red: 0.2, green: 0.75, blue: 0.95), Color(red: 0.1, green: 0.55, blue: 0.9)], symbol: "ellipsis.bubble.fill", ring: true, badge: true),
        AppItem(id: "car", colors: [Color(red: 0.2, green: 0.8, blue: 0.7), Color(red: 0.1, green: 0.65, blue: 0.6)], symbol: "car.front.waves.up.fill"),
        AppItem(id: "arc", colors: [Color(red: 0.22, green: 0.22, blue: 0.4), Color(red: 0.15, green: 0.15, blue: 0.3)], symbol: "arrow.turn.up.right"),
        AppItem(id: "phone", colors: [Color(red: 0.25, green: 0.8, blue: 0.4), Color(red: 0.15, green: 0.7, blue: 0.3)], symbol: "phone.fill")
    ],
    [
        AppItem(id: "camera", colors: [Color(white: 0.12), Color(white: 0.08)], symbol: "camera.fill"),
        AppItem(id: "three", colors: [Color(red: 0.5, green: 0.25, blue: 0.85), Color(red: 0.35, green: 0.15, blue: 0.65)], symbol: "3.circle.fill", badge: true),
        AppItem(id: "stripes", colors: [Color(red: 0.35, green: 0.3, blue: 0.9), Color(red: 0.2, green: 0.2, blue: 0.7)], symbol: "line.3.horizontal"),
        AppItem(id: "photos", colors: [Color(white: 0.96), Color(white: 0.88)], symbol: "camera.macro")
    ],
    [
        AppItem(id: "messages", colors: [Color(red: 1.0, green: 0.7, blue: 0.2), Color(red: 0.95, green: 0.45, blue: 0.2)], symbol: "text.bubble.fill", badge: true),
        AppItem(id: "wallet", colors: [Color(red: 0.9, green: 0.15, blue: 0.15), Color(red: 0.75, green: 0.1, blue: 0.1)], symbol: "rectangle.stack.fill"),
        AppItem(id: "weather", colors: [Color(red: 0.3, green: 0.7, blue: 0.95), Color(red: 0.2, green: 0.55, blue: 0.9)], symbol: "cloud.sun.fill"),
        AppItem(id: "arch", colors: [Color(red: 0.35, green: 0.25, blue: 0.5), Color(red: 0.25, green: 0.2, blue: 0.4)], symbol: "dot.radiowaves.up.forward")
    ],
    [
        AppItem(id: "reminders", colors: [Color(red: 0.3, green: 0.75, blue: 0.95), Color(red: 0.85, green: 0.4, blue: 0.9)], symbol: "sparkle"),
        AppItem(id: "settings", colors: [Color(white: 0.75), Color(white: 0.55)], symbol: "gearshape.fill")
    ]
]

// MARK: - Root view

struct ContentView: View {
    @State private var cleared: Set<String> = []

    private var notificationCount: Int {
        let total = 7
        return max(0, total - cleared.count)
    }

    var body: some View {
        ZStack {
            WallpaperView().ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                StatusHeader()
                    .padding(.top, 8)

                RemindersWidget(count: notificationCount)
                    .padding(.top, 36)

                IconGrid(cleared: $cleared)
                    .padding(.top, 28)

                Spacer()

                Text("WhatUp")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(.black.opacity(0.45)))
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 10)
            }
            .padding(.horizontal, 26)
        }
    }
}

// MARK: - Header (clock + weather)

struct StatusHeader: View {
    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        f.amSymbol = "am"
        f.pmSymbol = "pm"
        return f
    }()

    var body: some View {
        HStack {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(Self.formatter.string(from: context.date))
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(.white)
            }
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "cloud.sun.fill")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, .yellow)
                    .font(.system(size: 30))
                Text("83°")
                    .font(.system(size: 38, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
    }
}

// MARK: - Reminders widget

struct RemindersWidget: View {
    let count: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Circle()
                    .fill(LinearGradient(colors: [.cyan, .purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 34, height: 34)
                    .overlay(Image(systemName: "sparkle").foregroundStyle(.white).font(.system(size: 16, weight: .bold)))
                Text("Reminders")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(.white)
            }
            Text("\(count) Notification\(count == 1 ? "" : "s")")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(.white)
        }
    }
}

// MARK: - Icon grid

struct IconGrid: View {
    @Binding var cleared: Set<String>
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 18), count: 4)

    var body: some View {
        let items = grid.flatMap { $0 }
        LazyVGrid(columns: columns, alignment: .center, spacing: 22) {
            ForEach(items) { item in
                IconView(item: item, showBadge: item.badge && !cleared.contains(item.id))
                    .onTapGesture {
                        if item.badge { cleared.insert(item.id) }
                    }
            }
        }
    }
}

struct IconView: View {
    let item: AppItem
    let showBadge: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            Circle()
                .fill(LinearGradient(colors: item.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(
                    Circle().strokeBorder(.white, lineWidth: item.ring ? 3 : 0)
                )
                .overlay(
                    Image(systemName: item.symbol)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(item.id == "photos" ? Color.orange : .white)
                )
                .aspectRatio(1, contentMode: .fit)

            if showBadge {
                Circle()
                    .fill(.red)
                    .frame(width: 14, height: 14)
                    .offset(x: 2, y: 2)
            }
        }
    }
}

// MARK: - Wallpaper (starry sky + bare tree)

struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

struct WallpaperView: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.1, green: 0.08, blue: 0.1), Color(red: 0.27, green: 0.26, blue: 0.27)],
                    startPoint: .top, endPoint: .bottom
                )

                Canvas { ctx, size in
                    var rng = SeededGenerator(state: 42)
                    for _ in 0..<420 {
                        let x = CGFloat.random(in: 0...size.width, using: &rng)
                        let y = CGFloat.random(in: 0...(size.height * 0.8), using: &rng)
                        let r = CGFloat.random(in: 0.5...1.8, using: &rng)
                        let a = Double.random(in: 0.2...0.8, using: &rng)
                        ctx.fill(
                            Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)),
                            with: .color(.white.opacity(a))
                        )
                    }
                }

                TreeShape()
                    .stroke(Color(white: 0.15), style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                    .frame(width: geo.size.width * 0.9, height: geo.size.height * 0.45)
                    .position(x: geo.size.width * 0.55, y: geo.size.height * 0.78)

                VStack {
                    Spacer()
                    Rectangle()
                        .fill(Color(white: 0.08))
                        .frame(height: geo.size.height * 0.1)
                }
            }
        }
    }
}

struct TreeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * w, y: rect.minY + y * h) }

        // trunk
        p.move(to: pt(0.55, 1.0))
        p.addLine(to: pt(0.52, 0.6))
        // main branches
        p.addLine(to: pt(0.4, 0.4)); p.addLine(to: pt(0.2, 0.3))
        p.move(to: pt(0.52, 0.6)); p.addLine(to: pt(0.7, 0.4)); p.addLine(to: pt(0.85, 0.15))
        p.move(to: pt(0.4, 0.4)); p.addLine(to: pt(0.35, 0.1))
        p.move(to: pt(0.7, 0.4)); p.addLine(to: pt(0.95, 0.35))
        p.move(to: pt(0.52, 0.6)); p.addLine(to: pt(0.3, 0.65)); p.addLine(to: pt(0.1, 0.55))
        return p
    }
}

#Preview {
    ContentView()
}
