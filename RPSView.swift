import SwiftUI

struct RPSView: View {
    @State private var result = "Выбери свой ход"
    @State private var score = 0
    @State private var botScore = 0
    @State private var drawScore = 0
    private let options = ["Камень", "Ножницы", "Бумага"]
    private let icons = ["🪨", "✂️", "📄"]

    var body: some View {
        GameShell(title: "Камень • Ножницы • Бумага") {
            VStack(spacing: 24) {
                HStack {
                    scoreBox("ТЫ", score, ArenaStyle.cyan)
                    scoreBox("БОТ", botScore, ArenaStyle.pink)
                    scoreBox("НИЧЬИ", drawScore, ArenaStyle.purple)
                }
                Text(result).font(.title3.bold()).multilineTextAlignment(.center).foregroundStyle(.white)
                    .frame(height: 70)
                ForEach(options.indices, id: \.self) { i in
                    Button { play(i) } label: {
                        HStack { Text(icons[i]).font(.largeTitle); Text(options[i]).font(.headline); Spacer(); Image(systemName: "arrow.right") }
                            .padding().background(ArenaStyle.panel, in: RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(ArenaStyle.cyan.opacity(0.5)))
                    }.buttonStyle(.plain)
                }
                NeonButton(title: "Сбросить счёт", tint: ArenaStyle.pink) { score = 0; botScore = 0; drawScore = 0; result = "Выбери свой ход" }
            }
        }
    }
    private func scoreBox(_ name: String, _ value: Int, _ color: Color) -> some View {
        VStack { Text(name).font(.caption2.bold()).foregroundStyle(color); Text("\(value)").font(.title.bold()).foregroundStyle(.white) }
            .frame(maxWidth: .infinity).padding(10).background(ArenaStyle.panel, in: RoundedRectangle(cornerRadius: 13))
    }
    private func play(_ user: Int) {
        let bot = Int.random(in: 0...2)
        if user == bot { drawScore += 1; result = "Ничья! Вы оба выбрали \(options[user].lowercased())." }
        else if (user == 0 && bot == 1) || (user == 1 && bot == 2) || (user == 2 && bot == 0) {
            score += 1; result = "Ты выиграл! Бот выбрал: \(options[bot])."
        } else { botScore += 1; result = "Бот выиграл. Он выбрал: \(options[bot])." }
    }
}
