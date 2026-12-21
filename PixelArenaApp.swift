import SwiftUI

@main
struct PixelArenaApp: App {
    var body: some Scene {
        WindowGroup { HomeView() }
    }
}

enum ArenaStyle {
    static let bg = Color(red: 0.035, green: 0.045, blue: 0.11)
    static let panel = Color(red: 0.075, green: 0.09, blue: 0.19)
    static let cyan = Color(red: 0.15, green: 0.92, blue: 1.0)
    static let pink = Color(red: 1.0, green: 0.25, blue: 0.72)
    static let purple = Color(red: 0.58, green: 0.35, blue: 1.0)
}

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                ArenaStyle.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 22) {
                        VStack(spacing: 7) {
                            Text("PIXEL").font(.system(size: 42, weight: .black, design: .rounded))
                                .foregroundStyle(ArenaStyle.cyan)
                            Text("ARENA").font(.system(size: 35, weight: .black, design: .rounded))
                                .foregroundStyle(ArenaStyle.pink)
                            Text("OFFLINE ARCADE • PLAY ANYWHERE")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .tracking(2).foregroundStyle(.white.opacity(0.65))
                        }.padding(.top, 28)
                        VStack(spacing: 12) {
                            GameCard(title: "Крестики-нолики", subtitle: "Победи умного бота", symbol: "xmark", tint: ArenaStyle.cyan) {
                                TicTacToeView()
                            }
                            GameCard(title: "Камень • Ножницы • Бумага", subtitle: "Раунд против компьютера", symbol: "hand.raised.fill", tint: ArenaStyle.pink) {
                                RPSView()
                            }
                            GameCard(title: "Угадай число", subtitle: "Найди число от 1 до 100", symbol: "number", tint: ArenaStyle.purple) {
                                GuessView()
                            }
                            GameCard(title: "2048", subtitle: "Объединяй плитки и набирай очки", symbol: "square.grid.3x3.fill", tint: ArenaStyle.cyan) {
                                Game2048View()
                            }
                            GameCard(title: "Пятнашки", subtitle: "Собери числа по порядку", symbol: "square.grid.4x3.fill", tint: ArenaStyle.pink) {
                                FifteenPuzzleView()
                            }
                            GameCard(title: "Шашки", subtitle: "Тренируйся против бота", symbol: "checkerboard.rectangle", tint: ArenaStyle.purple) {
                                CheckersView()
                            }
                            GameCard(title: "Профиль игрока", subtitle: "Локальная статистика и достижения", symbol: "person.crop.circle.fill", tint: ArenaStyle.cyan) {
                                PlayerProfileView()
                            }
                        }
                        Text("Все игры работают без интернета").font(.footnote).foregroundStyle(.white.opacity(0.55))
                            .padding(.bottom, 24)
                    }.padding(.horizontal, 18)
                }
            }.toolbar(.hidden, for: .navigationBar)
        }.preferredColorScheme(.dark)
    }
}

struct GameCard<Destination: View>: View {
    let title: String
    let subtitle: String
    let symbol: String
    let tint: Color
    @ViewBuilder let destination: () -> Destination

    var body: some View {
        NavigationLink(destination: destination()) {
            HStack(spacing: 15) {
                Image(systemName: symbol).font(.system(size: 25, weight: .bold))
                    .foregroundStyle(tint).frame(width: 52, height: 52)
                    .background(tint.opacity(0.13), in: RoundedRectangle(cornerRadius: 15))
                VStack(alignment: .leading, spacing: 5) {
                    Text(title).font(.headline).foregroundStyle(.white)
                    Text(subtitle).font(.caption).foregroundStyle(.white.opacity(0.58))
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(tint)
            }.padding(16).background(ArenaStyle.panel, in: RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(tint.opacity(0.42), lineWidth: 1))
        }.buttonStyle(.plain)
    }
}

struct NeonButton: View {
    let title: String
    var tint: Color = ArenaStyle.cyan
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title.uppercased()).font(.system(size: 13, weight: .black, design: .rounded))
                .tracking(1).foregroundStyle(ArenaStyle.bg)
                .padding(.horizontal, 22).padding(.vertical, 13)
                .background(tint, in: Capsule())
        }
    }
}

struct GameShell<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    var body: some View {
        ZStack {
            ArenaStyle.bg.ignoresSafeArea()
            VStack(spacing: 20) {
                Text(title.uppercased()).font(.system(size: 25, weight: .black, design: .rounded))
                    .tracking(1.5).foregroundStyle(ArenaStyle.cyan).padding(.top, 12)
                content()
                Spacer(minLength: 10)
            }.padding(20)
        }.preferredColorScheme(.dark)
    }
}
