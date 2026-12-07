import SwiftUI

// MARK: - 分类

enum GameCategory: String, CaseIterable, Identifiable {
    case all = "全部"
    case arcade = "街机"
    case puzzle = "益智"
    case casual = "休闲"
    case action = "动作"
    case racing = "竞速"

    var id: String { rawValue }
}

// MARK: - 游戏

struct Game: Identifiable, Hashable {
    var id: String
    var name: String
    var category: GameCategory
    var rating: Double
    var players: String
    var likes: Int
    var desc: String
    var icon: String
    var colorTop: String
    var colorBottom: String
    var playable: Bool

    var topColor: Color { Color(hex: colorTop) }
    var bottomColor: Color { Color(hex: colorBottom) }

    var tags: [String] {
        var t = [category.rawValue, "单机"]
        if playable { t.append("可玩") } else { t.append("即将上线") }
        return t
    }
}

extension Color {
    init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: h).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

func formatCount(_ n: Int) -> String {
    if n >= 10000 {
        return String(format: "%.1f万", Double(n) / 10000)
    }
    return "\(n)"
}

// MARK: - 游戏库（目前只有贪吃蛇可玩，其余为占位）

enum GameCatalog {
    static let games: [Game] = [
        Game(id: "snake", name: "贪吃蛇", category: .arcade, rating: 4.8, players: "128万", likes: 96400,
             desc: "经典贪吃蛇，吃豆变长，别撞到墙和自己的身体。速度会越来越快，看你能活多久。",
             icon: "gamecontroller.fill", colorTop: "34C759", colorBottom: "0A7A2E", playable: true),
        Game(id: "tetris", name: "俄罗斯方块", category: .arcade, rating: 4.9, players: "210万", likes: 188200,
             desc: "方块不断下落，拼满整行即可消除。", icon: "square.stack.3d.up.fill",
             colorTop: "32ADE6", colorBottom: "0A6FA8", playable: false),
        Game(id: "game2048", name: "2048 数字拼图", category: .puzzle, rating: 4.7, players: "96万", likes: 72300,
             desc: "滑动合并相同的数字，一路冲到 2048。", icon: "square.grid.3x3.fill",
             colorTop: "FF9F0A", colorBottom: "C93400", playable: false),
        Game(id: "minesweeper", name: "扫雷", category: .puzzle, rating: 4.6, players: "74万", likes: 54100,
             desc: "排雷高手，点开格子，小心别踩到雷。", icon: "circle.dotted",
             colorTop: "5E5CE6", colorBottom: "2E2A8F", playable: false),
        Game(id: "breakout", name: "打砖块", category: .arcade, rating: 4.6, players: "83万", likes: 61800,
             desc: "移动挡板弹射小球，击碎所有砖块。", icon: "bolt.fill",
             colorTop: "FF375F", colorBottom: "A80E38", playable: false),
        Game(id: "memory", name: "记忆翻牌", category: .casual, rating: 4.5, players: "58万", likes: 41200,
             desc: "翻出相同的牌，考验你的记忆力。", icon: "rectangle.on.rectangle",
             colorTop: "FF2D92", colorBottom: "8F0E54", playable: false),
        Game(id: "racing", name: "极速赛车", category: .racing, rating: 4.7, players: "142万", likes: 105600,
             desc: "躲避来车，极速狂飙，别撞上。", icon: "car.fill",
             colorTop: "FF453A", colorBottom: "8F1D12", playable: false),
        Game(id: "jump", name: "跳一跳", category: .casual, rating: 4.4, players: "67万", likes: 48900,
             desc: "按住蓄力，跳到下一个方块，越跳越远。", icon: "arrow.up.right",
             colorTop: "30D5C8", colorBottom: "0E7A6E", playable: false),
        Game(id: "fruit", name: "水果切切", category: .action, rating: 4.6, players: "119万", likes: 87400,
             desc: "切开飞来的水果，千万别碰到炸弹。", icon: "scissors",
             colorTop: "B4F461", colorBottom: "4E8F0A", playable: false),
        Game(id: "jigsaw", name: "拼图", category: .puzzle, rating: 4.5, players: "45万", likes: 32700,
             desc: "把打乱的碎片拼回完整图片。", icon: "puzzlepiece.fill",
             colorTop: "AF52DE", colorBottom: "5E1E8F", playable: false),
        Game(id: "tank", name: "坦克大战", category: .action, rating: 4.8, players: "156万", likes: 121500,
             desc: "开着坦克出击，守住最后的基地。", icon: "shield.fill",
             colorTop: "AC8E68", colorBottom: "5C4526", playable: false),
        Game(id: "space", name: "太空射击", category: .action, rating: 4.7, players: "131万", likes: 98300,
             desc: "驾驶飞船穿越陨石雨，击落敌机。", icon: "rocket.fill",
             colorTop: "0A84FF", colorBottom: "1E2A78", playable: false),
    ]

    static var playable: [Game] { games.filter { $0.playable } }

    static func filtered(games: [Game], query: String, category: GameCategory) -> [Game] {
        var list = games
        if category != .all {
            list = list.filter { $0.category == category }
        }
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if !q.isEmpty {
            list = list.filter { $0.name.localizedCaseInsensitiveContains(q) }
        }
        return list
    }
}
