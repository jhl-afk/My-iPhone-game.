import SwiftUI

struct TicTacToeView: View {
    @State private var cells = Array(repeating: "", count: 9)
    @State private var status = "Твой ход — X"
    @State private var finished = false
    @State private var difficulty = "Сильный"
    private let wins = [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]]

    var body: some View {
        GameShell(title: "Крестики-нолики") {
            VStack(spacing: 18) {
                Picker("Сложность", selection: $difficulty) {
                    Text("Лёгкий").tag("Лёгкий")
                    Text("Сильный").tag("Сильный")
                }.pickerStyle(.segmented)
                Text(status).font(.headline).foregroundStyle(ArenaStyle.pink)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 9), count: 3), spacing: 9) {
                    ForEach(0..<9, id: \.self) { i in
                        Button { playerMove(i) } label: {
                            Text(cells[i].isEmpty ? " " : cells[i])
                                .font(.system(size: 42, weight: .black, design: .rounded))
                                .foregroundStyle(cells[i] == "X" ? ArenaStyle.cyan : ArenaStyle.pink)
                                .frame(maxWidth: .infinity).frame(height: 95)
                                .background(ArenaStyle.panel, in: RoundedRectangle(cornerRadius: 16))
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(ArenaStyle.purple.opacity(0.6), lineWidth: 1))
                        }.disabled(finished || !cells[i].isEmpty)
                    }
                }
                NeonButton(title: "Новая партия", tint: ArenaStyle.pink, action: reset)
            }
        }
    }

    private func winner(_ board: [String]) -> String? {
        for line in wins where board[line[0]] != "" && board[line[0]] == board[line[1]] && board[line[1]] == board[line[2]] { return board[line[0]] }
        return nil
    }
    private func playerMove(_ i: Int) {
        guard cells[i].isEmpty, !finished else { return }
        cells[i] = "X"
        if endCheck() { return }
        status = "Бот думает…"
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            botMove()
            _ = endCheck()
        }
    }
    private func botMove() {
        let empty = cells.indices.filter { cells[$0].isEmpty }
        guard !empty.isEmpty else { return }
        let move: Int
        if difficulty == "Сильный" {
            move = bestMove()
        } else {
            move = empty.randomElement()!
        }
        cells[move] = "O"
    }
    private func bestMove() -> Int {
        var best = -999
        var choice = cells.firstIndex(of: "")!
        for i in cells.indices where cells[i].isEmpty {
            var b = cells; b[i] = "O"
            let score = minimax(b, isMax: false, depth: 0)
            if score > best { best = score; choice = i }
        }
        return choice
    }
    private func minimax(_ board: [String], isMax: Bool, depth: Int) -> Int {
        if let w = winner(board) { return w == "O" ? 10 - depth : depth - 10 }
        if !board.contains("") { return 0 }
        var best = isMax ? -999 : 999
        for i in board.indices where board[i].isEmpty {
            var b = board; b[i] = isMax ? "O" : "X"
            let s = minimax(b, isMax: !isMax, depth: depth + 1)
            best = isMax ? max(best, s) : min(best, s)
        }
        return best
    }
    @discardableResult private func endCheck() -> Bool {
        if let w = winner(cells) {
            status = w == "X" ? "Ты победил! 🎉" : "Бот победил"
            finished = true; return true
        }
        if !cells.contains("") { status = "Ничья!"; finished = true; return true }
        status = "Твой ход — X"; return false
    }
    private func reset() { cells = Array(repeating: "", count: 9); status = "Твой ход — X"; finished = false }
}
