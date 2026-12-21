import SwiftUI

struct GuessView: View {
    @State private var secret = Int.random(in: 1...100)
    @State private var guess = ""
    @State private var message = "Я загадал число от 1 до 100."
    @State private var attempts = 0
    @State private var solved = false

    var body: some View {
        GameShell(title: "Угадай число") {
            VStack(spacing: 22) {
                Text("🤖").font(.system(size: 70))
                Text(message).font(.headline).multilineTextAlignment(.center).foregroundStyle(ArenaStyle.cyan)
                    .frame(minHeight: 65)
                TextField("Введи число", text: $guess).keyboardType(.numberPad)
                    .font(.system(size: 28, weight: .bold, design: .rounded)).multilineTextAlignment(.center)
                    .padding().background(ArenaStyle.panel, in: RoundedRectangle(cornerRadius: 15))
                    .overlay(RoundedRectangle(cornerRadius: 15).stroke(ArenaStyle.purple))
                Text("Попыток: \(attempts)").foregroundStyle(.white.opacity(0.65))
                NeonButton(title: "Проверить") { check() }.disabled(solved)
                NeonButton(title: "Новая загадка", tint: ArenaStyle.pink) { reset() }
            }
        }
    }
    private func check() {
        guard let n = Int(guess), (1...100).contains(n), !solved else { message = "Введи целое число от 1 до 100."; return }
        attempts += 1
        if n == secret { message = "Верно! Ты угадал за \(attempts) попыток 🎉"; solved = true }
        else { message = n < secret ? "Моё число больше ↑" : "Моё число меньше ↓" }
        guess = ""
    }
    private func reset() { secret = Int.random(in: 1...100); guess = ""; attempts = 0; solved = false; message = "Я загадал новое число от 1 до 100." }
}
