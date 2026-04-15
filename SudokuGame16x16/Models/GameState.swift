import Foundation

// MARK: - Game Statistics

struct GameStats: Codable {
    var gamesPlayed: Int = 0
    var gamesWon: Int = 0
    var bestTimes: [String: Int] = [:]   // difficulty.rawValue -> seconds
    var totalTimePlayed: Int = 0

    mutating func recordWin(difficulty: Difficulty, time: Int) {
        gamesPlayed += 1
        gamesWon += 1
        totalTimePlayed += time
        let key = difficulty.rawValue
        if let best = bestTimes[key] {
            bestTimes[key] = min(best, time)
        } else {
            bestTimes[key] = time
        }
    }

    func bestTime(for difficulty: Difficulty) -> String {
        guard let secs = bestTimes[difficulty.rawValue] else { return "--:--" }
        return formatTime(secs)
    }

    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

// MARK: - Saved Game

struct SavedGame: Codable {
    var cells: [[SudokuCell]]
    var solution: [[Int]]
    var difficulty: Difficulty
    var elapsedSeconds: Int
    var mistakeCount: Int
    var hintsUsed: Int
    var isPencilMode: Bool
    var savedAt: Date

    var progressPercent: Double {
        let total = 16 * 16
        let filled = cells.flatMap { $0 }.filter { !$0.isEmpty && !$0.isGiven }.count
        let given  = cells.flatMap { $0 }.filter { $0.isGiven }.count
        let toFill = total - given
        guard toFill > 0 else { return 100 }
        return Double(filled) / Double(toFill) * 100
    }

    var formattedTime: String {
        let m = elapsedSeconds / 60
        let s = elapsedSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

// MARK: - Persistence Manager

class GamePersistence {
    static let shared = GamePersistence()
    private init() {}

    private let savedGameKey = "sudoku16_saved_game"
    private let statsKey     = "sudoku16_stats"

    // MARK: Save / Load Game

    func saveGame(_ game: SavedGame) {
        if let data = try? JSONEncoder().encode(game) {
            UserDefaults.standard.set(data, forKey: savedGameKey)
        }
    }

    func loadGame() -> SavedGame? {
        guard let data = UserDefaults.standard.data(forKey: savedGameKey),
              let game = try? JSONDecoder().decode(SavedGame.self, from: data) else {
            return nil
        }
        return game
    }

    func deleteSavedGame() {
        UserDefaults.standard.removeObject(forKey: savedGameKey)
    }

    var hasSavedGame: Bool {
        UserDefaults.standard.data(forKey: savedGameKey) != nil
    }

    // MARK: Stats

    func loadStats() -> GameStats {
        guard let data = UserDefaults.standard.data(forKey: statsKey),
              let stats = try? JSONDecoder().decode(GameStats.self, from: data) else {
            return GameStats()
        }
        return stats
    }

    func saveStats(_ stats: GameStats) {
        if let data = try? JSONEncoder().encode(stats) {
            UserDefaults.standard.set(data, forKey: statsKey)
        }
    }

    func recordWin(difficulty: Difficulty, time: Int) {
        var stats = loadStats()
        stats.recordWin(difficulty: difficulty, time: time)
        saveStats(stats)
    }
}
