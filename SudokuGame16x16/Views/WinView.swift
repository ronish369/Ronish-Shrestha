import SwiftUI

struct WinView: View {
    @EnvironmentObject var vm: GameViewModel
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var confettiTrigger = false
    @State private var showStars = false

    var stats: GameStats { vm.loadStats() }

    var body: some View {
        ZStack {
            // Blurred dark backdrop
            Color.black.opacity(0.82)
                .ignoresSafeArea()

            // Confetti
            ConfettiView(trigger: confettiTrigger)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer()

                // Card
                VStack(spacing: 20) {

                    // Trophy icon
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [Color(hex: "#F7971E"), Color(hex: "#FFD200")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing))
                            .frame(width: 90, height: 90)
                            .shadow(color: Color(hex: "#F7971E").opacity(0.5), radius: 20)

                        Image(systemName: "trophy.fill")
                            .font(.system(size: 44))
                            .foregroundColor(.white)
                    }
                    .scaleEffect(showStars ? 1.0 : 0.3)
                    .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.1), value: showStars)

                    Text("Puzzle Solved!")
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundColor(.white)

                    // Difficulty badge
                    Text(vm.difficulty.rawValue.uppercased())
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(
                            Capsule().fill(LinearGradient(
                                colors: vm.difficulty.gradientColors,
                                startPoint: .leading, endPoint: .trailing))
                        )

                    // Stats row
                    HStack(spacing: 0) {
                        WinStatTile(label: "Time", value: vm.formattedTime,
                                    icon: "clock.fill", color: Color(hex: "#4FC3F7"))
                        WinStatTile(label: "Mistakes", value: "\(vm.mistakeCount)",
                                    icon: "xmark.circle.fill",
                                    color: vm.mistakeCount == 0 ? Color(hex: "#4CAF50") : Color(hex: "#FF6B6B"))
                        WinStatTile(label: "Hints", value: "\(vm.hintsUsed)",
                                    icon: "lightbulb.fill",
                                    color: vm.hintsUsed == 0 ? Color(hex: "#4CAF50") : Color(hex: "#FFD200"))
                    }
                    .padding(.horizontal, 4)

                    // Best time callout
                    if let bestSecs = stats.bestTimes[vm.difficulty.rawValue] {
                        let isNewBest = bestSecs == vm.elapsedSeconds
                        if isNewBest {
                            Label("New Best Time!", systemImage: "star.fill")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Color(hex: "#FFD200"))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule().fill(Color(hex: "#FFD200").opacity(0.12))
                                )
                        }
                    }

                    Divider().background(Color.white.opacity(0.12))

                    // Buttons
                    VStack(spacing: 12) {
                        // Play Again (same difficulty)
                        Button(action: {
                            withAnimation { vm.startNewGame(difficulty: vm.difficulty) }
                        }) {
                            HStack(spacing: 10) {
                                Image(systemName: "arrow.clockwise.circle.fill")
                                    .font(.system(size: 20))
                                Text("Play Again")
                                    .font(.system(size: 18, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(colors: [Color(hex: "#F7971E"), Color(hex: "#FFD200")],
                                               startPoint: .leading, endPoint: .trailing)
                                    .cornerRadius(16)
                            )
                        }

                        // Change Difficulty
                        Button(action: {
                            withAnimation { vm.phase = .menu }
                        }) {
                            HStack(spacing: 10) {
                                Image(systemName: "list.bullet")
                                    .font(.system(size: 18))
                                Text("Change Difficulty")
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                            }
                            .foregroundColor(.white.opacity(0.8))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.08))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.white.opacity(0.15), lineWidth: 1)
                                    )
                            )
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "#1a1a2e"), Color(hex: "#16213e")],
                                startPoint: .top, endPoint: .bottom)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 28)
                                .stroke(Color.white.opacity(0.10), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.5), radius: 30, x: 0, y: 15)
                )
                .padding(.horizontal, 24)
                .scaleEffect(scale)
                .opacity(opacity)

                Spacer()
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
            showStars = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                confettiTrigger = true
            }
        }
    }
}

// MARK: - Win Stat Tile

struct WinStatTile: View {
    let label: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 22, weight: .black, design: .monospaced))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.white.opacity(0.45))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(color.opacity(0.08))
        )
        .padding(.horizontal, 4)
    }
}

// MARK: - Simple Confetti

struct ConfettiView: View {
    let trigger: Bool
    @State private var particles: [ConfettiParticle] = []
    private let colors: [Color] = [
        Color(hex: "#F7971E"), Color(hex: "#FFD200"),
        Color(hex: "#4FC3F7"), Color(hex: "#4CAF50"),
        Color(hex: "#8E54E9"), Color(hex: "#FF6B6B")
    ]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { p in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(p.color)
                        .frame(width: p.width, height: p.height)
                        .position(x: p.x, y: p.y)
                        .rotationEffect(.degrees(p.rotation))
                        .opacity(p.opacity)
                }
            }
            .onChange(of: trigger) { fired in
                guard fired else { return }
                particles = (0..<80).map { _ in
                    ConfettiParticle(
                        x: CGFloat.random(in: 0...geo.size.width),
                        y: CGFloat.random(in: -40...0),
                        color: colors.randomElement()!,
                        width: CGFloat.random(in: 6...12),
                        height: CGFloat.random(in: 4...8),
                        rotation: Double.random(in: 0...360),
                        opacity: 1.0
                    )
                }
                withAnimation(.easeIn(duration: 1.8)) {
                    for i in particles.indices {
                        particles[i].y = geo.size.height + 60
                        particles[i].x += CGFloat.random(in: -60...60)
                        particles[i].rotation += Double.random(in: 180...720)
                        particles[i].opacity = 0
                    }
                }
            }
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var color: Color
    var width: CGFloat
    var height: CGFloat
    var rotation: Double
    var opacity: Double
}
