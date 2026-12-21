import SwiftUI

struct PlayerProfileView: View {
    @AppStorage("pixelArenaNickname") private var nickname = "Игрок"
    @AppStorage("pixelArenaLaunches") private var launches = 0

    var body: some View {
        GameShell(title: "Профиль игрока") {
            VStack(spacing: 20) {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 82)).foregroundStyle(ArenaStyle.cyan)
                TextField("Имя игрока", text: $nickname)
                    .font(.title2.bold()).multilineTextAlignment(.center)
                    .padding().background(ArenaStyle.panel, in: RoundedRectangle(cornerRadius: 14))
                VStack(spacing: 8) {
                    Text("PIXEL ARENA").font(.headline).foregroundStyle(ArenaStyle.pink)
                    Text("Локальный профиль").font(.caption).foregroundStyle(.white.opacity(0.6))
                    Text("Твои настройки сохраняются на устройстве.")
                        .font(.footnote).multilineTextAlignment(.center).foregroundStyle(.white.opacity(0.7))
                }.padding(20).frame(maxWidth: .infinity).background(ArenaStyle.panel, in: RoundedRectangle(cornerRadius: 18))
            }
        }
    }
}
