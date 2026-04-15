import Foundation
import SwiftUI
import Combine

enum GamePhase {
    case menu
    case playing
    case paused
    case won
}

class GameViewModel: ObservableObject {

    // MARK: - Published State

    @Published var cells: [[SudokuCell]] = []
    @Published var solution: [[Int]] = []
    @Published var difficulty: Difficulty = .easy
    @Published var phase: GamePhase = .menu
    @Published var selectedRow: Int? = nil
    @Published var selectedCol: Int? = nil
    @Published var isPencilMode: Bool = false
    @Published var elapsedSeconds: Int = 0
    @Published var mistakeCount: Int = 0
    @Published var hintsUsed: Int = 0
    @Published var showError: Bool = false
    @Published var errorMessage: String = ""
    @Published var numberCounts: [Int: Int] = [:]  // how many of each number are placed
    @Published var hasSavedGame: Bool = false

    // MARK: - Private

    private var timer: AnyCancellable?
    private let persistence = GamePersistence.shared
    private var undoStack: [[[SudokuCell]]] = []

    // MARK: - Init

    init() {
        hasSavedGame = persistence.hasSavedGame
    }

    // MARK: - Game Lifecycle

    func startNewGame(difficulty: Difficulty) {
        self.difficulty = difficulty
        self.elapsedSeconds = 0
        self.mistakeCount = 0
        self.hintsUsed = 0
        self.isPencilMode = false
        self.selectedRow = nil
        self.selectedCol = nil
        self.undoStack = []

        // Generate puzzle in background to keep UI responsive
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            let puzzleCells = SudokuGenerator.generate(difficulty: difficulty)
            let sol = self.buildSolution(from: puzzleCells, difficulty: difficulty)

            DispatchQueue.main.async {
                self.cells = puzzleCells
                self.solution = sol
                self.phase = .playing
                self.updateNumberCounts()
                self.startTimer()
            }
        }
    }

    func resumeSavedGame() {
        guard let saved = persistence.loadGame() else { return }
        cells          = saved.cells
        solution       = saved.solution
        difficulty     = saved.difficulty
        elapsedSeconds = saved.elapsedSeconds
        mistakeCount   = saved.mistakeCount
        hintsUsed      = saved.hintsUsed
        isPencilMode   = saved.isPencilMode
        selectedRow    = nil
        selectedCol    = nil
        undoStack      = []
        phase          = .playing
        updateNumberCounts()
        startTimer()
    }

    func pauseGame() {
        guard phase == .playing else { return }
        phase = .paused
        stopTimer()
        autoSave()
    }

    func unpauseGame() {
        guard phase == .paused else { return }
        phase = .playing
        startTimer()
    }

    func quitToMenu() {
        stopTimer()
        autoSave()
        phase = .menu
        hasSavedGame = persistence.hasSavedGame
        selectedRow = nil
        selectedCol = nil
    }

    // MARK: - Cell Selection

    func selectCell(row: Int, col: Int) {
        selectedRow = row
        selectedCol = col
        updateHighlights()
    }

    // MARK: - Input

    func enterNumber(_ num: Int) {
        guard phase == .playing,
              let row = selectedRow,
              let col = selectedCol else { return }

        let cell = cells[row][col]
        guard !cell.isGiven else { return }

        if isPencilMode {
            // Toggle pencil note
            saveUndoSnapshot()
            if cells[row][col].notes.contains(num) {
                cells[row][col].notes.remove(num)
            } else {
                cells[row][col].notes.insert(num)
            }
        } else {
            // Place number
            saveUndoSnapshot()
            cells[row][col].notes = []
            cells[row][col].value = num

            // Check for mistake
            if solution[row][col] != num {
                mistakeCount += 1
                cells[row][col].isError = true
            } else {
                cells[row][col].isError = false
                // Clear notes of same value in peers
                clearPeerNotes(row: row, col: col, value: num)
            }

            updateErrors()
            updateNumberCounts()
            checkWin()
        }
    }

    func eraseCell() {
        guard phase == .playing,
              let row = selectedRow,
              let col = selectedCol else { return }
        let cell = cells[row][col]
        guard !cell.isGiven else { return }

        saveUndoSnapshot()
        cells[row][col].value = 0
        cells[row][col].notes = []
        cells[row][col].isError = false
        updateErrors()
        updateNumberCounts()
    }

    func useHint() {
        guard phase == .playing,
              let row = selectedRow,
              let col = selectedCol else { return }
        let cell = cells[row][col]
        guard !cell.isGiven else { return }

        saveUndoSnapshot()
        let correct = solution[row][col]
        cells[row][col].value = correct
        cells[row][col].isGiven = true   // treat hint as given so it's locked
        cells[row][col].isError = false
        cells[row][col].notes = []
        hintsUsed += 1
        clearPeerNotes(row: row, col: col, value: correct)
        updateErrors()
        updateNumberCounts()
        checkWin()
    }

    func undo() {
        guard !undoStack.isEmpty else { return }
        cells = undoStack.removeLast()
        updateErrors()
        updateNumberCounts()
    }

    // MARK: - Pencil Toggle

    func togglePencilMode() {
        isPencilMode.toggle()
    }

    // MARK: - Save / Load

    func autoSave() {
        guard !cells.isEmpty else { return }
        let saved = SavedGame(
            cells: cells,
            solution: solution,
            difficulty: difficulty,
            elapsedSeconds: elapsedSeconds,
            mistakeCount: mistakeCount,
            hintsUsed: hintsUsed,
            isPencilMode: isPencilMode,
            savedAt: Date()
        )
        persistence.saveGame(saved)
        hasSavedGame = true
    }

    // MARK: - Timer

    private func startTimer() {
        stopTimer()
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.elapsedSeconds += 1
            }
    }

    private func stopTimer() {
        timer?.cancel()
        timer = nil
    }

    var formattedTime: String {
        let m = elapsedSeconds / 60
        let s = elapsedSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    // MARK: - Win Check

    private func checkWin() {
        if SudokuGenerator.isBoardComplete(cells) {
            phase = .won
            stopTimer()
            persistence.recordWin(difficulty: difficulty, time: elapsedSeconds)
            persistence.deleteSavedGame()
            hasSavedGame = false
        }
    }

    // MARK: - Helpers

    private func buildSolution(from puzzleCells: [[SudokuCell]], difficulty: Difficulty) -> [[Int]] {
        // The generator already has the solution embedded; rebuild by solving from givens
        var board = puzzleCells.map { row in row.map { $0.isGiven ? $0.value : 0 } }
        _ = SudokuGenerator.solve(&board)
        return board
    }

    private func saveUndoSnapshot() {
        undoStack.append(cells)
        if undoStack.count > 30 { undoStack.removeFirst() }
    }

    private func updateHighlights() {
        guard let selRow = selectedRow, let selCol = selectedCol else {
            for r in 0..<16 { for c in 0..<16 {
                cells[r][c].isSelected = false
                cells[r][c].isHighlighted = false
            }}
            return
        }
        let selVal = cells[selRow][selCol].value
        let boxR = (selRow / 4) * 4
        let boxC = (selCol / 4) * 4

        for r in 0..<16 {
            for c in 0..<16 {
                cells[r][c].isSelected = (r == selRow && c == selCol)
                let sameRow  = r == selRow
                let sameCol  = c == selCol
                let sameBox  = r >= boxR && r < boxR+4 && c >= boxC && c < boxC+4
                let sameVal  = selVal != 0 && cells[r][c].value == selVal
                cells[r][c].isHighlighted = (sameRow || sameCol || sameBox || sameVal) && !(r == selRow && c == selCol)
            }
        }
    }

    private func updateErrors() {
        let errorKeys = SudokuGenerator.findErrors(in: cells)
        for r in 0..<16 {
            for c in 0..<16 {
                cells[r][c].isError = errorKeys.contains("\(r)-\(c)")
            }
        }
    }

    private func updateNumberCounts() {
        var counts: [Int: Int] = [:]
        for num in 1...16 { counts[num] = 0 }
        for row in cells {
            for cell in row where cell.value != 0 {
                counts[cell.value, default: 0] += 1
            }
        }
        numberCounts = counts
    }

    private func clearPeerNotes(row: Int, col: Int, value: Int) {
        let boxR = (row / 4) * 4
        let boxC = (col / 4) * 4
        for r in 0..<16 {
            cells[r][col].notes.remove(value)
            cells[row][r].notes.remove(value)
        }
        for r in boxR..<(boxR+4) {
            for c in boxC..<(boxC+4) {
                cells[r][c].notes.remove(value)
            }
        }
    }

    // MARK: - Stats

    func loadStats() -> GameStats {
        persistence.loadStats()
    }

    // MARK: - Number completeness

    func isNumberComplete(_ num: Int) -> Bool {
        (numberCounts[num] ?? 0) >= 16
    }
}
