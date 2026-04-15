import SwiftUI

// MARK: - Number Pad

struct NumberPadView: View {
    @EnvironmentObject var vm: GameViewModel

    // Layout: 2 rows of 8 (values 1-16)
    private let rows: [[Int]] = [
        [1, 2, 3, 4, 5, 6, 7, 8],
        [9, 10, 11, 12, 13, 14, 15, 16]
    ]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 6) {
                    ForEach(row, id: \.self) { num in
                        NumberButton(
                            number: num,
                            isComplete: vm.isNumberComplete(num),
                            isSelected: selectedCellValue == num
                        ) {
                            vm.enterNumber(num)
                        }
                    }
                }
            }
        }
    }

    private var selectedCellValue: Int? {
        guard let r = vm.selectedRow, let c = vm.selectedCol else { return nil }
        let val = vm.cells[r][c].value
        return val == 0 ? nil : val
    }
}

struct NumberButton: View {
    let number: Int
    let isComplete: Bool
    let isSelected: Bool
    let action: () -> Void

    @State private var pressed = false

    private var displayText: String {
        SudokuCell.displayText(for: number)
    }

    var body: some View {
        Button(action: {
            guard !isComplete else { return }
            withAnimation(.spring(response: 0.15)) { pressed = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                pressed = false
                action()
            }
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(buttonBg)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(borderColor, lineWidth: 1.2)
                    )
                    .shadow(color: shadowColor, radius: pressed ? 2 : 5, x: 0, y: pressed ? 1 : 3)

                Text(displayText)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(textColor)
                    .opacity(isComplete ? 0.25 : 1)
            }
            .scaleEffect(pressed ? 0.90 : 1.0)
            .frame(height: 44)
            .frame(maxWidth: .infinity)
        }
        .disabled(isComplete)
    }

    private var buttonBg: some ShapeStyle {
        if isSelected {
            return AnyShapeStyle(
                LinearGradient(colors: [Color(hex: "#F7971E"), Color(hex: "#FFD200")],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            )
        }
        return AnyShapeStyle(Color.white.opacity(0.09))
    }

    private var borderColor: Color {
        if isSelected { return Color(hex: "#FFD200").opacity(0.6) }
        return Color.white.opacity(0.12)
    }

    private var textColor: Color {
        if isSelected { return .white }
        return .white.opacity(0.85)
    }

    private var shadowColor: Color {
        if isSelected { return Color(hex: "#F7971E").opacity(0.4) }
        return .black.opacity(0.3)
    }
}

// MARK: - Control Bar (Undo / Erase / Pencil / Hint)

struct ControlBarView: View {
    @EnvironmentObject var vm: GameViewModel

    var body: some View {
        HStack(spacing: 0) {
            ControlButton(icon: "arrow.uturn.backward", label: "Undo",
                          color: .white.opacity(0.8)) {
                vm.undo()
            }
            ControlButton(icon: "eraser.fill", label: "Erase",
                          color: .white.opacity(0.8)) {
                vm.eraseCell()
            }
            ControlButton(
                icon: vm.isPencilMode ? "pencil.circle.fill" : "pencil.circle",
                label: "Notes",
                color: vm.isPencilMode ? Color(hex: "#4FC3F7") : .white.opacity(0.8)
            ) {
                vm.togglePencilMode()
            }
            ControlButton(icon: "lightbulb.fill", label: "Hint",
                          color: Color(hex: "#FFD200")) {
                vm.useHint()
            }
        }
    }
}

struct ControlButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.15)) { pressed = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                pressed = false
                action()
            }
        }) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(color)
                Text(label)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(color.opacity(0.75))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(color.opacity(pressed ? 0.18 : 0.08))
            )
            .scaleEffect(pressed ? 0.92 : 1.0)
        }
        .padding(.horizontal, 4)
    }
}
