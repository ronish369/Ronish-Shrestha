import Foundation

/// Represents a single cell in the 16x16 Sudoku grid
struct SudokuCell: Codable, Equatable, Identifiable {
    let id: UUID
    var row: Int
    var col: Int
    var value: Int          // 0 = empty, 1-16 = filled
    var isGiven: Bool       // Pre-filled by puzzle generator
    var isSelected: Bool    // Currently selected by user
    var isHighlighted: Bool // Same row/col/box as selected
    var isError: Bool       // Conflicts with another cell
    var notes: Set<Int>     // Pencil notes (1-16)

    init(row: Int, col: Int, value: Int = 0, isGiven: Bool = false) {
        self.id = UUID()
        self.row = row
        self.col = col
        self.value = value
        self.isGiven = isGiven
        self.isSelected = false
        self.isHighlighted = false
        self.isError = false
        self.notes = []
    }

    var isEmpty: Bool { value == 0 }

    /// Display character: hex-style 1-9, A-G for 10-16
    var displayText: String {
        if value == 0 { return "" }
        if value <= 9 { return "\(value)" }
        let letters = ["A", "B", "C", "D", "E", "F", "G"]
        return letters[value - 10]
    }

    static func displayText(for val: Int) -> String {
        if val == 0 { return "" }
        if val <= 9 { return "\(val)" }
        let letters = ["A", "B", "C", "D", "E", "F", "G"]
        return letters[val - 10]
    }
}

// Custom Codable for Set<Int>
extension SudokuCell {
    enum CodingKeys: String, CodingKey {
        case id, row, col, value, isGiven, isSelected, isHighlighted, isError, notes
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        row = try container.decode(Int.self, forKey: .row)
        col = try container.decode(Int.self, forKey: .col)
        value = try container.decode(Int.self, forKey: .value)
        isGiven = try container.decode(Bool.self, forKey: .isGiven)
        isSelected = try container.decodeIfPresent(Bool.self, forKey: .isSelected) ?? false
        isHighlighted = try container.decodeIfPresent(Bool.self, forKey: .isHighlighted) ?? false
        isError = try container.decodeIfPresent(Bool.self, forKey: .isError) ?? false
        let notesArray = try container.decodeIfPresent([Int].self, forKey: .notes) ?? []
        notes = Set(notesArray)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(row, forKey: .row)
        try container.encode(col, forKey: .col)
        try container.encode(value, forKey: .value)
        try container.encode(isGiven, forKey: .isGiven)
        try container.encode(isSelected, forKey: .isSelected)
        try container.encode(isHighlighted, forKey: .isHighlighted)
        try container.encode(isError, forKey: .isError)
        try container.encode(Array(notes), forKey: .notes)
    }
}
