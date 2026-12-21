import SwiftUI

struct CheckersView: View {
    @State private var board: [[Int]] = []
    @State private var selected: (Int, Int)?
    @State private var status = "Твои белые шашки ходят первыми."
    @State private var ended = false

    // 0 empty, 1 player, 2 bot, 3 player king, 4 bot king
    var body: some View {
        GameShell(title: "Шашки") {
            VStack(spacing: 14) {
                Text(status).font(.caption).multilineTextAlignment(.center)
                    .foregroundStyle(ArenaStyle.cyan).frame(minHeight: 40)
                VStack(spacing: 2) {
                    ForEach(0..<8, id: \.self) { r in
                        HStack(spacing: 2) {
                            ForEach(0..<8, id: \.self) { c in
                                Button { tap(r, c) } label: {
                                    ZStack {
                                        Rectangle().fill((r+c).isMultiple(of: 2) ? Color(red: 0.12, green: 0.14, blue: 0.25) : Color(red: 0.35, green: 0.18, blue: 0.42))
                                        if board[r][c] != 0 {
                                            Circle().fill(board[r][c] == 1 || board[r][c] == 3 ? ArenaStyle.cyan : ArenaStyle.pink)
                                                .padding(5)
                                                .overlay(Circle().stroke(.white.opacity(0.75), lineWidth: 1.5).padding(5))
                                            if board[r][c] >= 3 { Text("♛").foregroundStyle(.white).font(.caption.bold()) }
                                        }
                                        if selected?.0 == r && selected?.1 == c {
                                            Rectangle().stroke(ArenaStyle.cyan, lineWidth: 3)
                                        }
                                    }.aspectRatio(1, contentMode: .fit)
                                }.buttonStyle(.plain)
                            }
                        }
                    }
                }
                NeonButton(title: "Новая партия", tint: ArenaStyle.pink) { reset() }
                Text("Упрощённые правила: обычный ход по диагонали, взятие через шашку. Дамки ходят на один шаг.")
                    .font(.caption2).foregroundStyle(.white.opacity(0.55)).multilineTextAlignment(.center)
            }
        }.onAppear { if board.isEmpty { reset() } }
    }

    private func reset() {
        board = Array(repeating: Array(repeating: 0, count: 8), count: 8)
        for r in 0..<3 { for c in 0..<8 where (r+c) % 2 == 1 { board[r][c] = 2 } }
        for r in 5..<8 { for c in 0..<8 where (r+c) % 2 == 1 { board[r][c] = 1 } }
        selected = nil; ended = false; status = "Твои белые шашки ходят первыми."
    }
    private func isPlayer(_ v: Int) -> Bool { v == 1 || v == 3 }
    private func isBot(_ v: Int) -> Bool { v == 2 || v == 4 }

    private func tap(_ r: Int, _ c: Int) {
        guard !ended else { return }
        if let s = selected {
            if isLegal(from: s, to: (r,c), player: true) {
                perform(from: s, to: (r,c))
                selected = nil
                if checkEnd() { return }
                botTurn()
                _ = checkEnd()
            } else if isPlayer(board[r][c]) { selected = (r,c) }
            else { selected = nil }
        } else if isPlayer(board[r][c]) { selected = (r,c) }
    }
    private func isLegal(from a: (Int,Int), to b: (Int,Int), player: Bool) -> Bool {
        guard (0..<8).contains(b.0), (0..<8).contains(b.1), board[b.0][b.1] == 0 else { return false }
        let piece = board[a.0][a.1]
        let direction = player ? -1 : 1
        let dr = b.0-a.0, dc = abs(b.1-a.1)
        guard dc == abs(dr) else { return false }
        if abs(dr) == 1 {
            return piece >= 3 || dr == direction
        }
        if abs(dr) == 2 {
            let mid = ((a.0+b.0)/2, (a.1+b.1)/2)
            return (player ? isBot(board[mid.0][mid.1]) : isPlayer(board[mid.0][mid.1])) &&
                (piece >= 3 || dr == direction)
        }
        return false
    }
    private func perform(from a: (Int,Int), to b: (Int,Int)) {
        var piece = board[a.0][a.1]
        board[a.0][a.1] = 0
        if abs(b.0-a.0) == 2 { board[(a.0+b.0)/2][(a.1+b.1)/2] = 0 }
        if piece == 1 && b.0 == 0 { piece = 3 }
        if piece == 2 && b.0 == 7 { piece = 4 }
        board[b.0][b.1] = piece
    }
    private func botTurn() {
        var moves: [((Int,Int),(Int,Int))] = []
        for r in 0..<8 { for c in 0..<8 where isBot(board[r][c]) {
            for dr in -2...2 where dr != 0 {
                for dc in [-2, -1, 1, 2] {
                    let target = (r+dr,c+dc)
                    if isLegal(from: (r,c), to: target, player: false) { moves.append(((r,c),target)) }
                }
            }
        }}
        if let move = moves.randomElement() {
            perform(from: move.0, to: move.1)
            status = "Ходи ты."
        } else {
            status = "У бота нет ходов. Ты победил! 🎉"; ended = true
        }
    }
    private func checkEnd() -> Bool {
        let playerCount = board.flatMap{$0}.filter{isPlayer($0)}.count
        let botCount = board.flatMap{$0}.filter{isBot($0)}.count
        if playerCount == 0 { status = "Бот победил."; ended = true; return true }
        if botCount == 0 { status = "Ты победил! 🎉"; ended = true; return true }
        return false
    }
}
