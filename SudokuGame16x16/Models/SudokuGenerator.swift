import Foundation

/// Generates and validates 16x16 Sudoku puzzles
class SudokuGenerator {

    static let size = 16
    static let boxSize = 4  // 4x4 boxes

    // MARK: - Public API

    /// Generate a complete, valid 16x16 Sudoku puzzle with a given difficulty
    static func generate(difficulty: Difficulty) -> [[SudokuCell]] {
        var solution = generateSolution()
        let puzzle = createPuzzle(from: solution, difficulty: difficulty)
        return puzzle
    }

    /// Generate a solved 16x16 board
    static func generateSolution() -> [[Int]] {
        var board = Array(repeating: Array(repeating: 0, count: size), count: size)
        fillBoard(&board)
        return board
    }

    // MARK: - Board Filling

    /// Fill board using backtracking with shuffled candidates
    private static func fillBoard(_ board: inout [[Int]]) {
        _ = solveFill(&board)
    }

    @discardableResult
    private static func solveFill(_ board: inout [[Int]]) -> Bool {
        guard let (row, col) = findEmpty(board) else { return true }

        var candidates = Array(1...size)
        candidates.shuffle()

        for num in candidates {
            if isValid(board, row: row, col: col, num: num) {
                board[row][col] = num
                if solveFill(&board) { return true }
                board[row][col] = 0
            }
        }
        return false
    }

    // MARK: - Puzzle Creation

    /// Remove cells from a solved board to create the puzzle
    private static func createPuzzle(from solution: [[Int]], difficulty: Difficulty) -> [[SudokuCell]] {
        let total = size * size
        let toRemove = total - difficulty.givenCellCount

        // Build initial cells
        var cells: [[SudokuCell]] = solution.enumerated().map { r, row in
            row.enumerated().map { c, val in
                SudokuCell(row: r, col: c, value: val, isGiven: true)
            }
        }

        // Positions to potentially remove
        var positions = (0..<total).map { ($0 / size, $0 % size) }
        positions.shuffle()

        var removed = 0
        for (r, c) in positions {
            guard removed < toRemove else { break }
            let backup = cells[r][c].value
            cells[r][c].value = 0
            cells[r][c].isGiven = false

            // Verify puzzle still has a unique solution (lightweight check)
            var flatBoard = cells.map { row in row.map { $0.value } }
            if hasUniqueSolution(&flatBoard) {
                removed += 1
            } else {
                // Restore
                cells[r][c].value = backup
                cells[r][c].isGiven = true
            }
        }

        return cells
    }

    // MARK: - Validation

    static func isValid(_ board: [[Int]], row: Int, col: Int, num: Int) -> Bool {
        // Check row
        if board[row].contains(num) { return false }

        // Check column
        if board.map({ $0[col] }).contains(num) { return false }

        // Check 4x4 box
        let boxRow = (row / boxSize) * boxSize
        let boxCol = (col / boxSize) * boxSize
        for r in boxRow..<(boxRow + boxSize) {
            for c in boxCol..<(boxCol + boxSize) {
                if board[r][c] == num { return false }
            }
        }
        return true
    }

    /// Check if the board has a unique solution using limited backtracking
    private static func hasUniqueSolution(_ board: inout [[Int]]) -> Bool {
        var count = 0
        countSolutions(&board, count: &count)
        return count == 1
    }

    private static func countSolutions(_ board: inout [[Int]], count: inout Int) {
        guard count < 2 else { return }
        guard let (row, col) = findEmpty(board) else {
            count += 1
            return
        }
        for num in 1...size {
            if isValid(board, row: row, col: col, num: num) {
                board[row][col] = num
                countSolutions(&board, count: &count)
                board[row][col] = 0
            }
        }
    }

    // MARK: - Solve

    /// Solve a board using backtracking — returns true if solvable
    static func solve(_ board: inout [[Int]]) -> Bool {
        guard let (row, col) = findEmpty(board) else { return true }
        for num in 1...size {
            if isValid(board, row: row, col: col, num: num) {
                board[row][col] = num
                if solve(&board) { return true }
                board[row][col] = 0
            }
        }
        return false
    }

    // MARK: - Helpers

    private static func findEmpty(_ board: [[Int]]) -> (Int, Int)? {
        for r in 0..<size {
            for c in 0..<size {
                if board[r][c] == 0 { return (r, c) }
            }
        }
        return nil
    }

    /// Check if the full board is valid (no conflicts)
    static func isBoardComplete(_ cells: [[SudokuCell]]) -> Bool {
        let board = cells.map { row in row.map { $0.value } }
        // All filled
        for r in 0..<size {
            for c in 0..<size {
                if board[r][c] == 0 { return false }
            }
        }
        // No conflicts
        for r in 0..<size {
            for c in 0..<size {
                let val = board[r][c]
                var temp = board
                temp[r][c] = 0
                if !isValid(temp, row: r, col: c, num: val) { return false }
            }
        }
        return true
    }

    /// Find all cells that conflict with their peers
    static func findErrors(in cells: [[SudokuCell]]) -> Set<String> {
        var errors: Set<String> = []
        let board = cells.map { row in row.map { $0.value } }

        for r in 0..<size {
            for c in 0..<size {
                let val = board[r][c]
                guard val != 0 else { continue }

                // Check row
                for cc in 0..<size where cc != c {
                    if board[r][cc] == val {
                        errors.insert("\(r)-\(c)")
                        errors.insert("\(r)-\(cc)")
                    }
                }
                // Check col
                for rr in 0..<size where rr != r {
                    if board[rr][c] == val {
                        errors.insert("\(r)-\(c)")
                        errors.insert("\(rr)-\(c)")
                    }
                }
                // Check box
                let br = (r / boxSize) * boxSize
                let bc = (c / boxSize) * boxSize
                for rr in br..<(br + boxSize) {
                    for cc in bc..<(bc + boxSize) where !(rr == r && cc == c) {
                        if board[rr][cc] == val {
                            errors.insert("\(r)-\(c)")
                            errors.insert("\(rr)-\(cc)")
                        }
                    }
                }
            }
        }
        return errors
    }
}
