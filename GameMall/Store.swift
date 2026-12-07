import SwiftUI

// MARK: - 评论

struct Comment: Identifiable, Codable, Hashable {
    var id: String = UUID().uuidString
    var author: String
    var text: String
    var likes: Int
    var date: String
}

private struct StoreSnapshot: Codable {
    var likedGameIds: [String]
    var favIds: [String]
    var playedIds: [String]
    var comments: [String: [Comment]]
    var likedCommentIds: [String]
    var soundOn: Bool
    var notificationsOn: Bool
    var nickname: String
}

// MARK: - 全局数据（点赞 / 收藏 / 玩过 / 评论 / 设置，本地持久化）

final class Store: ObservableObject {
    @Published var likedGameIds: Set<String> = [] { didSet { save() } }
    @Published var favIds: Set<String> = [] { didSet { save() } }
    @Published var playedIds: [String] = [] { didSet { save() } }
    @Published var comments: [String: [Comment]] = [:] { didSet { save() } }
    @Published var likedCommentIds: Set<String> = [] { didSet { save() } }
    @Published var soundOn: Bool = true { didSet { save() } }
    @Published var notificationsOn: Bool = true { didSet { save() } }
    @Published var nickname: String = "玩家9527" { didSet { save() } }

    private let key = "gamemall.store.v1"

    init() {
        load()
    }

    // MARK: 点赞 / 收藏

    func toggleLike(game: Game) {
        if likedGameIds.contains(game.id) { likedGameIds.remove(game.id) } else { likedGameIds.insert(game.id) }
    }

    func toggleFav(game: Game) {
        if favIds.contains(game.id) { favIds.remove(game.id) } else { favIds.insert(game.id) }
    }

    func likeCount(for game: Game) -> Int {
        game.likes + (likedGameIds.contains(game.id) ? 1 : 0)
    }

    // MARK: 玩过

    func markPlayed(_ id: String) {
        playedIds.removeAll { $0 == id }
        playedIds.insert(id, at: 0)
        playedIds = Array(playedIds.prefix(10))
    }

    // MARK: 评论

    func addComment(gameId: String, text: String) {
        let c = Comment(author: nickname, text: text, likes: 0, date: "刚刚")
        var list = comments[gameId] ?? []
        list.insert(c, at: 0)
        comments[gameId] = list
    }

    func toggleCommentLike(gameId: String, comment: Comment) {
        guard var list = comments[gameId],
              let idx = list.firstIndex(where: { $0.id == comment.id }) else { return }
        if likedCommentIds.contains(comment.id) {
            likedCommentIds.remove(comment.id)
            list[idx].likes = max(0, list[idx].likes - 1)
        } else {
            likedCommentIds.insert(comment.id)
            list[idx].likes += 1
        }
        comments[gameId] = list
    }

    func myComments() -> [(game: Game, comment: Comment)] {
        var out: [(Game, Comment)] = []
        for game in GameCatalog.games {
            for c in comments[game.id] ?? [] where c.author == nickname {
                out.append((game, c))
            }
        }
        return out
    }

    func resetAll() {
        likedGameIds = []
        favIds = []
        playedIds = []
        comments = Self.seedComments()
        likedCommentIds = []
        soundOn = true
        notificationsOn = true
        nickname = "玩家9527"
    }

    // MARK: 持久化

    private func save() {
        let snap = StoreSnapshot(
            likedGameIds: Array(likedGameIds),
            favIds: Array(favIds),
            playedIds: playedIds,
            comments: comments,
            likedCommentIds: Array(likedCommentIds),
            soundOn: soundOn,
            notificationsOn: notificationsOn,
            nickname: nickname
        )
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let snap = try? JSONDecoder().decode(StoreSnapshot.self, from: data) else {
            comments = Self.seedComments()
            return
        }
        likedGameIds = Set(snap.likedGameIds)
        favIds = Set(snap.favIds)
        playedIds = snap.playedIds
        comments = snap.comments
        likedCommentIds = Set(snap.likedCommentIds)
        soundOn = snap.soundOn
        notificationsOn = snap.notificationsOn
        nickname = snap.nickname
    }

    // MARK: 种子评论

    static func seedComments() -> [String: [Comment]] {
        func c(_ author: String, _ text: String, _ likes: Int, _ date: String) -> Comment {
            Comment(author: author, text: text, likes: likes, date: date)
        }
        return [
            "snake": [
                c("阿杰", "小时候的回忆！现在手机上玩手感居然还不错，越到后面越刺激。", 328, "2小时前"),
                c("小雨", "最高分才 120，速度一快就手忙脚乱，有人能到 300 吗？", 156, "5小时前"),
                c("老玩家", "建议加个加速键，玩久了节奏有点慢。", 89, "昨天"),
            ],
            "tetris": [
                c("方块大王", "消除四行的音效太爽了，根本停不下来。", 412, "1小时前"),
                c("阿杰", "等这个上线等了好久了，什么时候能玩？", 97, "3小时前"),
            ],
            "racing": [
                c("追风少年", "看封面就想飙车了，上线了我第一个玩。", 203, "4小时前"),
                c("小雨", "希望能有排行榜，跟朋友比比谁开得快。", 141, "昨天"),
            ],
            "game2048": [
                c("数字控", "2048 我能一把通关，就问还有谁。", 178, "2小时前"),
                c("阿杰", "这个真的很上头，一局接一局。", 64, "昨天"),
            ],
            "minesweeper": [
                c("排雷专家", "扫雷才是真正的益智之王，拼的就是逻辑。", 95, "6小时前"),
                c("小雨", "第一下就踩雷的举手。", 72, "昨天"),
            ],
            "breakout": [
                c("弹射手", "打砖块配上这个画风，绝了。", 58, "昨天"),
            ],
            "memory": [
                c("记忆大师", "翻牌比的是记忆，16 张牌我全记得住。", 41, "昨天"),
            ],
            "jump": [
                c("跳跳虎", "跳一跳太考验手感了，蓄力 0.1 秒的差距就是生死。", 87, "昨天"),
            ],
            "fruit": [
                c("水果忍者", "切水果解压神器，炸弹千万别碰。", 133, "3小时前"),
            ],
            "jigsaw": [
                c("拼图达人", "拼图适合睡前慢慢玩，很治愈。", 52, "昨天"),
            ],
            "tank": [
                c("坦克手", "守住基地！小时候和表哥两人一台机子的快乐。", 176, "5小时前"),
            ],
            "space": [
                c("星际飞行员", "太空射击的弹幕看着就过瘾，赶紧上线。", 119, "昨天"),
            ],
        ]
    }
}
