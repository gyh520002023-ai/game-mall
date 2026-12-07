import SwiftUI

// MARK: - 游戏详情（截图 / 标签 / 点赞 / 评论）

struct GameDetailView: View {
    let game: Game
    let onPlay: () -> Void

    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var newComment = ""
    @State private var toast: String? = nil

    private var gameComments: [Comment] {
        store.comments[game.id] ?? []
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        // 封面
                        ZStack {
                            LinearGradient(colors: [game.topColor, game.bottomColor], startPoint: .topLeading, endPoint: .bottomTrailing)
                                .frame(height: 230)
                            Image(systemName: game.icon)
                                .font(.system(size: 100, weight: .bold))
                                .foregroundStyle(.white.opacity(0.9))
                            if !game.playable {
                                Text("即将上线")
                                    .font(.system(size: 12, weight: .bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Color.black.opacity(0.55))
                                    .clipShape(Capsule())
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                                    .padding(14)
                            }
                        }

                        VStack(alignment: .leading, spacing: 14) {
                            // 标题 + 收藏
                            HStack {
                                Text(game.name).font(.system(size: 26, weight: .heavy))
                                Spacer()
                                Button { withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { store.toggleFav(game: game) } } label: {
                                    Image(systemName: store.favIds.contains(game.id) ? "heart.fill" : "heart")
                                        .font(.system(size: 22))
                                        .foregroundStyle(store.favIds.contains(game.id) ? .red : .secondary)
                                }
                                .frame(width: 44, height: 44)
                                .background(Color.white.opacity(0.08))
                                .clipShape(Circle())
                            }

                            // 评分 / 人数 / 点赞
                            HStack(spacing: 12) {
                                Label(String(format: "%.1f", game.rating), systemImage: "star.fill")
                                    .foregroundStyle(.yellow)
                                Label("\(game.players)人在玩", systemImage: "person.2.fill")
                                LikeButton(liked: store.likedGameIds.contains(game.id), count: store.likeCount(for: game)) {
                                    store.toggleLike(game: game)
                                }
                            }
                            .font(.system(size: 13, weight: .semibold))

                            // 标签
                            HStack(spacing: 8) {
                                ForEach(game.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.system(size: 12, weight: .semibold))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color.white.opacity(0.1))
                                        .clipShape(Capsule())
                                }
                            }

                            Text(game.desc)
                                .font(.system(size: 15))
                                .foregroundStyle(.white.opacity(0.85))

                            // 开始游戏
                            Button(action: {
                                if game.playable {
                                    onPlay()
                                } else {
                                    toast = "「\(game.name)」即将上线，敬请期待"
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) { toast = nil }
                                }
                            }) {
                                Text(game.playable ? "开始游戏" : "即将上线")
                                    .font(.system(size: 17, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(game.playable ? Color.green : Color.white.opacity(0.15))
                                    .foregroundStyle(game.playable ? .black : .secondary)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(ScaleButtonStyle())

                            // 游戏截图
                            Text("游戏截图").font(.system(size: 18, weight: .bold))
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(0..<3, id: \.self) { idx in
                                        ScreenshotCard(game: game, index: idx)
                                    }
                                }
                            }

                            // 评论区
                            HStack {
                                Text("评论").font(.system(size: 18, weight: .bold))
                                Text("\(gameComments.count)").font(.system(size: 14)).foregroundStyle(.secondary)
                                Spacer()
                            }
                            VStack(spacing: 0) {
                                ForEach(gameComments) { comment in
                                    CommentRow(game: game, comment: comment)
                                    Divider().background(Color.white.opacity(0.08))
                                }
                            }
                            .padding(.bottom, 90)
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .background(Color(red: 0.05, green: 0.05, blue: 0.08))

                // 写评论
                VStack(spacing: 0) {
                    Divider().background(Color.white.opacity(0.12))
                    HStack(spacing: 10) {
                        TextField("写下你的评论…", text: $newComment)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Capsule())
                        Button {
                            let text = newComment.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !text.isEmpty else { return }
                            withAnimation { store.addComment(gameId: game.id, text: text) }
                            newComment = ""
                        } label: {
                            Text("发送")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(.black)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(newComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color.green)
                                .clipShape(Capsule())
                        }
                        .disabled(newComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color(red: 0.07, green: 0.07, blue: 0.1))
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
            .overlay(alignment: .top) {
                if let toast {
                    Text(toast)
                        .font(.system(size: 14, weight: .semibold))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.white.opacity(0.92))
                        .foregroundStyle(.black)
                        .clipShape(Capsule())
                        .shadow(radius: 8)
                        .padding(.top, 8)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - 截图卡片（程序化绘制的游戏画面）

struct ScreenshotCard: View {
    let game: Game
    let index: Int

    var body: some View {
        ZStack {
            LinearGradient(colors: [game.topColor.opacity(0.85), game.bottomColor], startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(spacing: 6) {
                Image(systemName: game.icon)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.white.opacity(0.95))
                Text(screenshotLabel)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
            }
            // 装饰圆点
            Circle().fill(Color.white.opacity(0.12)).frame(width: 70, height: 70).offset(x: -60, y: -50)
            Circle().fill(Color.white.opacity(0.08)).frame(width: 46, height: 46).offset(x: 62, y: 52)
        }
        .frame(width: 150, height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var screenshotLabel: String {
        switch index {
        case 0: return "主界面"
        case 1: return "游戏进行中"
        default: return "结算画面"
        }
    }
}

// MARK: - 评论行

struct CommentRow: View {
    let game: Game
    let comment: Comment
    @EnvironmentObject private var store: Store

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(Color(hex: "5E5CE6"))
                .frame(width: 36, height: 36)
                .overlay(
                    Text(String(comment.author.prefix(1)))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                )
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(comment.author).font(.system(size: 14, weight: .semibold))
                    Text(comment.date).font(.system(size: 12)).foregroundStyle(.secondary)
                }
                Text(comment.text).font(.system(size: 14)).foregroundStyle(.white.opacity(0.9))
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                        store.toggleCommentLike(gameId: game.id, comment: comment)
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: store.likedCommentIds.contains(comment.id) ? "hand.thumbsup.fill" : "hand.thumbsup")
                        Text("\(comment.likes)")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(store.likedCommentIds.contains(comment.id) ? .green : .secondary)
                }
                .buttonStyle(.plain)
                .padding(.top, 2)
            }
            Spacer()
        }
        .padding(.vertical, 12)
    }
}
