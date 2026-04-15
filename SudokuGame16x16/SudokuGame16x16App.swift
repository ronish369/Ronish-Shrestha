import SwiftUI

@main
struct SudokuGame16x16App: App {
    @StateObject private var vm = GameViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
                .preferredColorScheme(.dark)
        }
    }
}
