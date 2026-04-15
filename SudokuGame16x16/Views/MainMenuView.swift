import SwiftUI

struct MainMenuView: View {
    @EnvironmentObject var vm: GameViewModel
    @State private var showDifficultyPicker = false
    @State private var animateTitle = false
    @State private var showStats = false

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(hex: "#0F0C29"), Color(hex: "#302B63"), Color(hex: "#24243E")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Decorative grid pattern
            GridPatternBackground()
                .opacity(0.06)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: Header
                VStack(spacing: 8) {
                    Text("SUDOKU")
                        .font(.system(size: 52, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "#F7971E"), Color(hex: "#FFD200")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .scaleEffect(animateTitle ? 1 : 0.8)
                        .opacity(animateTitle ? 1 : 0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7), value: animateTitle)

                    Text("16 × 16")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .opacity(animateTitle ? 1 : 0)
                        .animation(.easeIn(duration: 0.4).delay(0.3), value: animateTitle)
                }
                .padding(.top, 60)

                // Mini preview grid
                MiniGridPreview()
                    .frame(width: 140, height: 140)
                    .padding(.vertical, 32)
                    .opacity(animateTitle ? 1 : 0)
                    .animation(.easeIn(duration: 0.5).delay(0.4), value: animateTitle)

                Spacer()

                // MARK: Buttons
                VStack(spacing: 14) {

                    // Continue (only if save exists)
                    if vm.hasSavedGame {
                        ContinueGameCard(vm: vm)
                            .transition(.move(edge: .leading).combined(with: .opacity))
                    }

                    // New Game
                    MenuButton(
                        title: "New Game",
                        icon: "plus.circle.fill",
                        gradient: [Color(hex: "#F7971E"), Color(hex: "#FFD200")]
                    ) {
                        withAnimation(.spring()) { showDifficultyPicker = true }
                    }

                    // Statistics
                    MenuButton(
                        title: "Statistics",
                        icon: "chart.bar.fill",
                        gradient: [Color(hex: "#4776E6"), Color(hex: "#8E54E9")]
                    ) {
                        showStats = true
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 50)
            }
        }
        .onAppear { animateTitle = true }
        .sheet(isPresented: $showDifficultyPicker) {
            DifficultyPickerSheet(isPresented: $showDifficultyPicker)
                .environmentObject(vm)
        }
        .sheet(isPresented: $showStats) {
            StatsView(isPresented: $showStats)
                .environmentObject(vm)
        }
    }
}

// MARK: - Menu Button

struct MenuButton: View {
    let title: String
    let icon: String
    let gradient: [Color]
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.2)) { isPressed = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                isPressed = false
                action()
            }
        }) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                Text(title)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .opacity(0.6)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 18)
            .background(
                LinearGradient(colors: gradient, startPoint: .leading, endPoint: .trailing)
                    .cornerRadius(18)
                    .shadow(color: gradient.first!.opacity(0.5), radius: 10, x: 0, y: 6)
            )
            .scaleEffect(isPressed ? 0.96 : 1.0)
        }
    }
}

// MARK: - Continue Game Card

struct ContinueGameCard: View {
    let vm: GameViewModel

    var body: some View {
        Button(action: { vm.resumeSavedGame() }) {
            HStack(spacing: 14) {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(Color(hex: "#00F260"))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Continue Game")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    if let saved = GamePersistence.shared.loadGame() {
                        Text("\(saved.difficulty.rawValue) · \(saved.formattedTime) · \(Int(saved.progressPercent))% done")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color(hex: "#00F260").opacity(0.4), lineWidth: 1.5)
                    )
            )
        }
    }
}

// MARK: - Difficulty Picker Sheet

struct DifficultyPickerSheet: View {
    @EnvironmentObject var vm: GameViewModel
    @Binding var isPresented: Bool

    var body: some View {
        ZStack {
            Color(hex: "#0F0C29").ignoresSafeArea()

            VStack(spacing: 0) {
                // Handle
                Capsule()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 40, height: 5)
                    .padding(.top, 12)
                    .padding(.bottom, 24)

                Text("Choose Difficulty")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.bottom, 28)

                VStack(spacing: 14) {
                    ForEach(Difficulty.allCases) { difficulty in
                        DifficultyCard(difficulty: difficulty) {
                            isPresented = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                vm.startNewGame(difficulty: difficulty)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
    }
}

struct DifficultyCard: View {
    let difficulty: Difficulty
    let action: () -> Void
    @State private var isPressed = false

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.2)) { isPressed = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                isPressed = false
                action()
            }
        }) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: difficulty.gradientColors,
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing))
                        .frame(width: 50, height: 50)
                    Image(systemName: difficulty.iconName)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(difficulty.rawValue)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text(difficulty.description)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.55))
                }

                Spacer()

                // Best time badge
                let best = GamePersistence.shared.loadStats().bestTime(for: difficulty)
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Best")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.4))
                    Text(best)
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(difficulty.color)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.07))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(difficulty.color.opacity(0.3), lineWidth: 1.5)
                    )
            )
            .scaleEffect(isPressed ? 0.96 : 1.0)
        }
    }
}

// MARK: - Stats View

struct StatsView: View {
    @EnvironmentObject var vm: GameViewModel
    @Binding var isPresented: Bool
    var stats: GameStats { vm.loadStats() }

    var body: some View {
        ZStack {
            Color(hex: "#0F0C29").ignoresSafeArea()
            VStack(spacing: 0) {
                Capsule()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 40, height: 5)
                    .padding(.top, 12)
                    .padding(.bottom, 24)

                Text("Statistics")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.bottom, 28)

                // Overall stats
                HStack(spacing: 0) {
                    StatTile(label: "Played",  value: "\(stats.gamesPlayed)")
                    StatTile(label: "Won",     value: "\(stats.gamesWon)")
                    StatTile(label: "Win %",
                             value: stats.gamesPlayed > 0
                                ? "\(Int(Double(stats.gamesWon)/Double(stats.gamesPlayed)*100))%"
                                : "0%")
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)

                // Best times per difficulty
                VStack(spacing: 12) {
                    ForEach(Difficulty.allCases) { diff in
                        HStack {
                            Image(systemName: diff.iconName)
                                .foregroundColor(diff.color)
                                .frame(width: 28)
                            Text(diff.rawValue)
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                            Spacer()
                            Text("Best: \(stats.bestTime(for: diff))")
                                .font(.system(size: 15, weight: .bold, design: .monospaced))
                                .foregroundColor(diff.color)
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.07))
                        )
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
            }
        }
        .presentationDetents([.medium, .large])
    }
}

struct StatTile: View {
    let label: String
    let value: String
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.07)))
        .padding(.horizontal, 4)
    }
}

// MARK: - Mini Grid Preview

struct MiniGridPreview: View {
    var body: some View {
        Canvas { ctx, size in
            let cellSize = size.width / 16
            let boxSize  = cellSize * 4
            let colors: [Color] = [
                Color(hex: "#F7971E").opacity(0.7),
                Color(hex: "#4776E6").opacity(0.7),
                Color(hex: "#00F260").opacity(0.7),
                Color(hex: "#8E54E9").opacity(0.7)
            ]
            for box in 0..<4 {
                let br = (box / 2) * 4
                let bc = (box % 2) * 4
                for r in 0..<4 {
                    for c in 0..<4 {
                        let x = Double(bc + c) * cellSize
                        let y = Double(br + r) * cellSize
                        let rect = CGRect(x: x + 1, y: y + 1, width: cellSize - 2, height: cellSize - 2)
                        let opacity = Double.random(in: 0.15...0.8)
                        ctx.fill(Path(roundedRect: rect, cornerRadius: 2),
                                 with: .color(colors[box].opacity(opacity)))
                    }
                }
            }
            // Box borders
            for i in 0..<5 {
                let pos = Double(i) * boxSize
                let lineWidth: Double = i % 1 == 0 ? 2 : 1
                ctx.stroke(Path { p in
                    p.move(to: CGPoint(x: pos, y: 0))
                    p.addLine(to: CGPoint(x: pos, y: size.height))
                }, with: .color(.white.opacity(0.4)), lineWidth: lineWidth)
                ctx.stroke(Path { p in
                    p.move(to: CGPoint(x: 0, y: pos))
                    p.addLine(to: CGPoint(x: size.width, y: pos))
                }, with: .color(.white.opacity(0.4)), lineWidth: lineWidth)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.15), lineWidth: 1))
    }
}

// MARK: - Grid Pattern Background

struct GridPatternBackground: View {
    var body: some View {
        Canvas { ctx, size in
            let spacing: Double = 30
            var x: Double = 0
            while x < size.width {
                ctx.stroke(Path { p in
                    p.move(to: CGPoint(x: x, y: 0))
                    p.addLine(to: CGPoint(x: x, y: size.height))
                }, with: .color(.white), lineWidth: 0.5)
                x += spacing
            }
            var y: Double = 0
            while y < size.height {
                ctx.stroke(Path { p in
                    p.move(to: CGPoint(x: 0, y: y))
                    p.addLine(to: CGPoint(x: size.width, y: y))
                }, with: .color(.white), lineWidth: 0.5)
                y += spacing
            }
        }
    }
}
