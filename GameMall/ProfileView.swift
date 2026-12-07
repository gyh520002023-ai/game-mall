import SwiftUI

// MARK: - 我的

struct ProfileView: View {
    @EnvironmentObject private var store: Store
    @State private var showSettings = false
    @State private var showEditName = false
    @State private var nameDraft = ""

    private var playedGames: [Game] {
        store.playedIds.compactMap { id in GameCatalog.games.first { $0.id == id } }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.05, blue: 0.08).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // 头像 + 昵称
                        HStack(spacing: 14) {
                            Circle()
                                .fill(LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 68, height: 68)
                                .overlay(
                                    Text(String(store.nickname.prefix(1)))
                                        .font(.system(size: 30, weight: .heavy))
                                        .foregroundStyle(.black)
                                )
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    Text(store.nickname).font(.system(size: 20, weight: .bold))
                                    Button { nameDraft = store.nickname; showEditName = true } label: {
                                        Image(systemName: "pencil").font(.system(size: 12)).foregroundStyle(.secondary)
                                    }
                                }
                                Text("Lv.12 · 资深玩家").font(.system(size: 13)).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button { showSettings = true } label: {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 20))
                                    .foregroundStyle(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Color.white.opacity(0.1))
                                    .clipShape(Circle())
                            }
                        }

                        // 数据统计
                        HStack(spacing: 0) {
                            StatCell(value: "\(store.favIds.count)", label: "收藏")
                            StatCell(value: "\(store.playedIds.count)", label: "玩过")
                            StatCell(value: "\(store.likedGameIds.count)", label: "点赞")
                            StatCell(value: "\(store.myComments().count)", label: "评论")
                        }
                        .padding(.vertical, 14)
                        .background(Color.white.opacity(0.07))
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                        // 最近玩过
                        if !playedGames.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("最近玩过").font(.system(size: 18, weight: .bold))
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(playedGames) { game in
                                            VStack(spacing: 6) {
                                                ZStack {
                                                    LinearGradient(colors: [game.topColor, game.bottomColor], startPoint: .topLeading, endPoint: .bottomTrailing)
                                                    Image(systemName: game.icon)
                                                        .font(.system(size: 26, weight: .bold))
                                                        .foregroundStyle(.white)
                                                }
                                                .frame(width: 72, height: 72)
                                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                                Text(game.name).font(.system(size: 12, weight: .semibold)).lineLimit(1)
                                            }
                                            .frame(width: 72)
                                        }
                                    }
                                }
                            }
                        }

                        // 我的评论
                        let mine = store.myComments()
                        if !mine.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("我的评论").font(.system(size: 18, weight: .bold))
                                VStack(spacing: 0) {
                                    ForEach(mine, id: \.comment.id) { item in
                                        HStack(alignment: .top, spacing: 10) {
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(item.game.name).font(.system(size: 13, weight: .semibold)).foregroundStyle(.green)
                                                Text(item.comment.text).font(.system(size: 14)).foregroundStyle(.white.opacity(0.9))
                                                Text("\(item.comment.date) · \(item.comment.likes) 个赞")
                                                    .font(.system(size: 12)).foregroundStyle(.secondary)
                                            }
                                            Spacer()
                                        }
                                        .padding(.vertical, 10)
                                        Divider().background(Color.white.opacity(0.08))
                                    }
                                }
                                .padding(.horizontal, 14)
                                .background(Color.white.opacity(0.07))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                        }

                        // 设置入口
                        Button { showSettings = true } label: {
                            HStack {
                                Image(systemName: "gearshape").foregroundStyle(.secondary)
                                Text("设置").font(.system(size: 16, weight: .semibold))
                                Spacer()
                                Image(systemName: "chevron.right").font(.system(size: 13)).foregroundStyle(.secondary)
                            }
                            .padding(14)
                            .background(Color.white.opacity(0.07))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showSettings) {
                SettingsView().environmentObject(store)
            }
            .alert("修改昵称", isPresented: $showEditName) {
                TextField("昵称", text: $nameDraft)
                Button("取消", role: .cancel) {}
                Button("保存") {
                    let name = nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !name.isEmpty { store.nickname = name }
                }
            }
        }
    }
}

private struct StatCell: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.system(size: 19, weight: .heavy))
            Text(label).font(.system(size: 12)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 设置

struct SettingsView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var showResetConfirm = false

    var body: some View {
        NavigationStack {
            List {
                Section("偏好") {
                    Toggle("音效", isOn: $store.soundOn)
                    Toggle("游戏通知", isOn: $store.notificationsOn)
                }
                Section("数据") {
                    Button(role: .destructive) { showResetConfirm = true } label: {
                        Text("清除全部数据（点赞 / 收藏 / 评论）")
                    }
                }
                Section("关于") {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.1.0").foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("开发者")
                        Spacer()
                        Text("benediq").foregroundStyle(.secondary)
                    }
                    Text("游戏商城 v1.1：底部导航、评论、点赞、动效、详情、我的、设置。")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
            .alert("确定清除全部数据吗？", isPresented: $showResetConfirm) {
                Button("取消", role: .cancel) {}
                Button("清除", role: .destructive) { store.resetAll() }
            } message: {
                Text("点赞、收藏、玩过记录和你发的评论都会被清除，恢复成初始状态。")
            }
        }
        .preferredColorScheme(.dark)
    }
}
