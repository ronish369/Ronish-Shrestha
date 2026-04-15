import SwiftUI

// MARK: - Main Sudoku Grid

struct SudokuGridView: View {
    @EnvironmentObject var vm: GameViewModel
    let geometry: GeometryProxy

    private var gridSize: CGFloat {
        min(geometry.size.width - 8, geometry.size.height * 0.58)
    }
    private var cellSize: CGFloat { gridSize / 16 }

    var body: some View {
        ZStack {
            // Cell backgrounds + content
            VStack(spacing: 0) {
                ForEach(0..<16, id: \.self) { row in
                    HStack(spacing: 0) {
                        ForEach(0..<16, id: \.self) { col in
                            CellView(
                                cell: vm.cells[row][col],
                                cellSize: cellSize
                            )
                            .onTapGesture {
                                vm.selectCell(row: row, col: col)
                            }
                        }
                    }
                }
            }
            .frame(width: gridSize, height: gridSize)

            // Grid lines overlay
            GridLinesOverlay(gridSize: gridSize, cellSize: cellSize)
        }
        .frame(width: gridSize, height: gridSize)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.white.opacity(0.12), lineWidth: 1.5)
        )
        .shadow(color: .black.opacity(0.35), radius: 14, x: 0, y: 8)
    }
}

// MARK: - Single Cell

struct CellView: View {
    let cell: SudokuCell
    let cellSize: CGFloat

    private var bgColor: Color {
        if cell.isSelected    { return Color(hex: "#F7971E").opacity(0.85) }
        if cell.isError       { return Color(hex: "#F44336").opacity(0.22) }
        if cell.isHighlighted { return Color.white.opacity(0.09) }
        return Color.clear
    }

    private var textColor: Color {
        if cell.isSelected    { return .white }
        if cell.isError       { return Color(hex: "#FF6B6B") }
        if cell.isGiven       { return .white }
        return Color(hex: "#4FC3F7")   // user-entered: light blue
    }

    var body: some View {
        ZStack {
            // Background
            Rectangle()
                .fill(bgColor)
                .frame(width: cellSize, height: cellSize)

            if cell.value != 0 {
                // Value
                Text(cell.displayText)
                    .font(.system(size: valueFontSize, weight: cell.isGiven ? .bold : .semibold,
                                  design: .rounded))
                    .foregroundColor(textColor)
                    .minimumScaleFactor(0.5)

            } else if !cell.notes.isEmpty {
                // Notes grid (4x4)
                NotesGridView(notes: cell.notes, cellSize: cellSize)
            }
        }
        .frame(width: cellSize, height: cellSize)
    }

    private var valueFontSize: CGFloat {
        // Scale down for smaller cells
        max(cellSize * 0.50, 8)
    }
}

// MARK: - Notes Grid (4×4 for values 1–16)

struct NotesGridView: View {
    let notes: Set<Int>
    let cellSize: CGFloat

    private var noteSize: CGFloat { cellSize / 4 }
    private var noteFontSize: CGFloat { max(noteSize * 0.6, 5) }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<4, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<4, id: \.self) { col in
                        let num = row * 4 + col + 1
                        Text(notes.contains(num) ? SudokuCell.displayText(for: num) : "")
                            .font(.system(size: noteFontSize, weight: .medium, design: .monospaced))
                            .foregroundColor(Color(hex: "#81D4FA").opacity(0.75))
                            .frame(width: noteSize, height: noteSize)
                    }
                }
            }
        }
    }
}

// MARK: - Grid Lines Overlay

struct GridLinesOverlay: View {
    let gridSize: CGFloat
    let cellSize: CGFloat

    var body: some View {
        Canvas { ctx, size in
            // Minor lines (every cell)
            for i in 1..<16 {
                let pos = cellSize * CGFloat(i)
                let isBox = i % 4 == 0

                let minorColor = Color.white.opacity(0.07)
                let majorColor = Color.white.opacity(0.30)
                let lineColor  = isBox ? majorColor : minorColor
                let lineWidth: CGFloat = isBox ? 1.8 : 0.5

                // Vertical
                ctx.stroke(Path { p in
                    p.move(to: CGPoint(x: pos, y: 0))
                    p.addLine(to: CGPoint(x: pos, y: size.height))
                }, with: .color(lineColor), lineWidth: lineWidth)

                // Horizontal
                ctx.stroke(Path { p in
                    p.move(to: CGPoint(x: 0, y: pos))
                    p.addLine(to: CGPoint(x: size.width, y: pos))
                }, with: .color(lineColor), lineWidth: lineWidth)
            }

            // Outer border
            ctx.stroke(Path(CGRect(origin: .zero, size: size)),
                       with: .color(.white.opacity(0.25)), lineWidth: 2)
        }
        .frame(width: gridSize, height: gridSize)
        .allowsHitTesting(false)
    }
}
