import SwiftUI

struct GameView: View {
    @EnvironmentObject var vm: GameViewModel
    @State private var showPauseMenu = false
    @State private var showQuitConfirm = false

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(hex: "#0F0C29"), Color(hex: "#302B63"), Color(hex: "#24243E")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            GeometryReader { geo in
                VStack(spacing: 0) {

                    // MARK: Top Bar
                    GameTopBar(showPauseMenu: $showPauseMenu)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // MARK: Mistake / Hint counters
                    HStack(spacing: 20) {
                        Label("\(vm.mistakeCount) mistakes", systemImage: "xmark.circle.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(vm.mistakeCount > 0 ? Color(hex: "#FF6B6B") : .white.opacity(0.4))
                        Spacer()
                        Label("\(vm.hintsUsed) hints used", systemImage: "lightbulb.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(vm.hintsUsed > 0 ? Color(hex: "#FFD200") : .white.opacity(0.4))
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 6)
                    .padding(.bottom, 8)

                    // MARK: Grid
                    if !vm.cells.isEmpty {
                        SudokuGridView(geometry: geo)
                            .environmentObject(vm)
                            .padding(.horizontal, 4)
                    } else {
                        // Loading spinner while puzzle generates
                        Spacer()
                        VStack(spacing: 16) {
                            ProgressView()
                                .progressViewStyle(.circular)
                                .tint(.white)
                                .scaleEffect(1.4)
                            Text("Generating puzzle…")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        Spacer()
                    }

                    Spacer(minLength: 8)

                    // MARK: Controls + Number Pad
                    if !vm.cells.isEmpty {
                        VStack(spacing: 12) {
                            ControlBarView()
                                .padding(.horizontal, 16)

                            NumberPadView()
                                .padding(.horizontal, 12)
                        }
                        .padding(.bottom, geo.safeAreaInsets.bottom + 12)
                    }
                }
            }

            // MARK: Pause Overlay
            if vm.phase == .paused {
                PauseOverlayView(
                    showQuitConfirm: $showQuitConfirm,
                    onResume: { vm.unpauseGame() }
                )
                .transition(.opacity)
            }

            // MARK: Win Overlay
            if vm.phase == .won {
                WinView()
                    .environmentObject(vm)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showQuitConfirm) {
            QuitConfirmSheet(
                isPresented: $showQuitConfirm,
                onSaveAndQuit: {
                    showQuitConfirm = false
                    showPauseMenu = false
                    vm.quitToMenu()
                },
                onQuitWithoutSave: {
                    GamePersistence.shared.deleteSavedGame()
                    showQuitConfirm = false
                    showPauseMenu = false
                    vm.phase = .menu
                    vm.hasSavedGame = false
                }
            )
        }
        .onChange(of: showPauseMenu) { pausing in
            if pausing { vm.pauseGame() } else { vm.unpauseGame() }
        }
    }
}

// MARK: - Top Bar

struct GameTopBar: View {
    @EnvironmentObject var vm: GameViewModel
    @Binding var showPauseMenu: Bool

    var body: some View {
        HStack(spacing: 12) {
            // Difficulty badge
            Text(vm.difficulty.rawValue.uppercased())
                .font(.system(size: 12, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(LinearGradient(colors: vm.difficulty.gradientColors,
                                            startPoint: .leading,
                                            endPoint: .trailing))
                )

            Spacer()

            // Timer
            HStack(spacing: 6) {
                Image(systemName: "clock.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.5))
                Text(vm.formattedTime)
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }

            Spacer()

            // Pause button
            Button(action: { showPauseMenu.toggle() }) {
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.white.opacity(0.75))
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Pause Overlay

struct PauseOverlayView: View {
    @EnvironmentObject var vm: GameViewModel
    @Binding var showQuitConfirm: Bool
    let onResume: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.75)
                .ignoresSafeArea()
                .blur(radius: 0)

            VStack(spacing: 24) {
                // Pause icon
                Image(systemName: "pause.circle.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.white.opacity(0.8))

                Text("Game Paused")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundColor(.white)

                // Timer stopped
                Text(vm.formattedTime)
                    .font(.system(size: 22, weight: .bold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.55))

                VStack(spacing: 14) {
                    PauseMenuButton(title: "Resume", icon: "play.fill",
                                    gradient: [Color(hex: "#F7971E"), Color(hex: "#FFD200")],
                                    action: onResume)

                    PauseMenuButton(title: "Save & Quit", icon: "square.and.arrow.down.fill",
                                    gradient: [Color(hex: "#4776E6"), Color(hex: "#8E54E9")]) {
                        showQuitConfirm = true
                    }
                }
                .padding(.horizontal, 40)
            }
        }
    }
}

struct PauseMenuButton: View {
    let title: String
    let icon: String
    let gradient: [Color]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(colors: gradient, startPoint: .leading, endPoint: .trailing)
                    .cornerRadius(16)
            )
        }
    }
}

// MARK: - Quit Confirm Sheet

struct QuitConfirmSheet: View {
    @Binding var isPresented: Bool
    let onSaveAndQuit: () -> Void
    let onQuitWithoutSave: () -> Void

    var body: some View {
        ZStack {
            Color(hex: "#0F0C29").ignoresSafeArea()
            VStack(spacing: 24) {
                Capsule()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 40, height: 5)
                    .padding(.top, 12)

                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 44))
                    .foregroundColor(Color(hex: "#FFD200"))

                Text("Quit Game?")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundColor(.white)

                Text("Your progress will be saved so you can continue later.")
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)

                VStack(spacing: 12) {
                    Button(action: onSaveAndQuit) {
                        Text("Save & Return to Menu")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(colors: [Color(hex: "#4776E6"), Color(hex: "#8E54E9")],
                                               startPoint: .leading, endPoint: .trailing)
                                    .cornerRadius(16)
                            )
                    }

                    Button(action: onQuitWithoutSave) {
                        Text("Quit Without Saving")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "#FF6B6B"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color(hex: "#FF6B6B").opacity(0.4), lineWidth: 1.5)
                            )
                    }

                    Button(action: { isPresented = false }) {
                        Text("Cancel")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
            }
        }
        .presentationDetents([.medium])
    }
}
