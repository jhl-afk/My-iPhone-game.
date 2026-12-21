import SwiftUI

struct FifteenPuzzleView: View {
    @State private var tiles: [Int] = []
    @State private var moves = 0
    @State private var message = "Собери числа от 1 до 15."
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 7), count: 4)

    var body: some View {
        GameShell(title: "Пятнашки") {
            VStack(spacing: 18) {
                Text("Ходы: \(moves)").font(.headline).foregroundStyle(ArenaStyle.cyan)
                Text(message).font(.caption).foregroundStyle(.white.opacity(0.7))
                LazyVGrid(columns: columns, spacing: 7) {
                    ForEach(0..<16, id: \.self) { i in
                        Button { tap(i) } label: {
                            Text(tiles[i] == 0 ? "" : "\(tiles[i])")
                                .font(.system(size: 26, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity).frame(height: 76)
                                .background(tiles[i] == 0 ? ArenaStyle.bg : ArenaStyle.panel,
                                            in: RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12)
                                    .stroke(tiles[i] == 0 ? ArenaStyle.bg : ArenaStyle.pink.opacity(0.65)))
                        }.buttonStyle(.plain)
                    }
                }
                NeonButton(title: "Новая игра", tint: ArenaStyle.pink) { newGame() }
            }
        }.onAppear { if tiles.isEmpty { newGame() } }
    }

    private func tap(_ i: Int) {
        guard let empty = tiles.firstIndex(of: 0) else { return }
        let adjacent = abs(i / 4 - empty / 4) + abs(i % 4 - empty % 4) == 1
        guard adjacent else { return }
        tiles.swapAt(i, empty); moves += 1
        if tiles == Array(1...15) + [0] { message = "Победа! Отличная работа 🎉" }
    }
    private func newGame() {
        tiles = Array(1...15) + [0]
        // A series of legal moves guarantees a solvable shuffled board.
        var previousEmpty = -1
        for _ in 0..<180 {
            let empty = tiles.firstIndex(of: 0)!
            let options = (0..<16).filter {
                abs($0 / 4 - empty / 4) + abs($0 % 4 - empty % 4) == 1 && $0 != previousEmpty
            }
            if let next = options.randomElement() {
                tiles.swapAt(empty, next); previousEmpty = empty
            }
        }
        moves = 0; message = "Собери числа от 1 до 15."
    }
}
