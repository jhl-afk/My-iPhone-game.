import SwiftUI

struct Game2048View: View {
    @State private var board = Array(repeating: 0, count: 16)
    @State private var score = 0
    @State private var message = "Свайпай, чтобы объединять одинаковые плитки."
    @State private var startPoint: CGPoint?

    var body: some View {
        GameShell(title: "2048") {
            VStack(spacing: 15) {
                HStack {
                    Text("СЧЁТ  \(score)").font(.headline).foregroundStyle(ArenaStyle.cyan)
                    Spacer()
                    NeonButton(title: "Заново", tint: ArenaStyle.pink) { reset() }
                }
                Text(message).font(.caption).foregroundStyle(.white.opacity(0.7)).multilineTextAlignment(.center)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 7), count: 4), spacing: 7) {
                    ForEach(0..<16, id: \.self) { i in
                        Text(board[i] == 0 ? "" : "\(board[i])")
                            .font(.system(size: 23, weight: .black, design: .rounded))
                            .foregroundStyle(board[i] >= 8 ? ArenaStyle.bg : .white)
                            .frame(maxWidth: .infinity).frame(height: 72)
                            .background(tileColor(board[i]), in: RoundedRectangle(cornerRadius: 10))
                    }
                }
                .gesture(DragGesture(minimumDistance: 20).onEnded { value in
                    let dx = value.translation.width, dy = value.translation.height
                    if abs(dx) > abs(dy) { move(dx > 0 ? .right : .left) }
                    else { move(dy > 0 ? .down : .up) }
                })
                Text("Свайпни по полю в нужную сторону").font(.caption2).foregroundStyle(ArenaStyle.cyan)
            }
        }.onAppear { if board.allSatisfy({ $0 == 0 }) { addTile(); addTile() } }
    }
    private enum Direction { case left, right, up, down }
    private func tileColor(_ n: Int) -> Color {
        if n == 0 { return ArenaStyle.panel }
        let colors: [Color] = [ArenaStyle.purple, ArenaStyle.pink, ArenaStyle.cyan, .orange, .yellow]
        return colors[min(4, max(0, Int(log2(Double(n))) - 1))]
    }
    private func move(_ direction: Direction) {
        let old = board
        for line in 0..<4 {
            var indexes = (0..<4).map { offset -> Int in
                switch direction {
                case .left: return line * 4 + offset
                case .right: return line * 4 + (3 - offset)
                case .up: return offset * 4 + line
                case .down: return (3 - offset) * 4 + line
                }
            }
            var values = indexes.map { board[$0] }.filter { $0 != 0 }
            var merged: [Int] = []; var i = 0
            while i < values.count {
                if i + 1 < values.count && values[i] == values[i+1] {
                    let v = values[i] * 2; merged.append(v); score += v; i += 2
                } else { merged.append(values[i]); i += 1 }
            }
            merged += Array(repeating: 0, count: 4 - merged.count)
            for (j, index) in indexes.enumerated() { board[index] = merged[j] }
        }
        if old != board { addTile() }
        if board.contains(2048) { message = "2048! Отличная игра! 🎉" }
        else if !canMove() { message = "Ходов больше нет. Начни заново!" }
    }
    private func addTile() {
        let empty = board.indices.filter { board[$0] == 0 }
        if let index = empty.randomElement() { board[index] = Int.random(in: 0..<10) == 0 ? 4 : 2 }
    }
    private func canMove() -> Bool {
        if board.contains(0) { return true }
        for r in 0..<4 { for c in 0..<4 {
            let i = r * 4 + c
            if c < 3 && board[i] == board[i+1] { return true }
            if r < 3 && board[i] == board[i+4] { return true }
        }}
        return false
    }
    private func reset() { board = Array(repeating: 0, count: 16); score = 0; message = "Свайпай, чтобы объединять одинаковые плитки."; addTile(); addTile() }
}
