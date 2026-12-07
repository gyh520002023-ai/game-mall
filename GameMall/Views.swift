import SwiftUI

// MARK: - 首页

struct ContentView: View {
    @AppStorage("favIds") private var favIdsString: String = ""

    @State private var searchText = ""
    @State private var category: GameCategory = .all
    @State private var selectedGame: Game? = nil
    @State private var playingGame: Game? = nil
    @State private var showFavoritesOnly = false
    @State private var toast: String? = nil

    private var favIds: Set<String> {
        Set(favIdsString.split(separator: ",").map(String.init))
    }

    private var filtered: [Game] {
        var list = GameCatalog.filtered(games: GameCatalog.games, query: searchText, category: category)
        if showFavoritesOnly {
            list = list.filter { favIds.contains($0.id) }
        }
        return list
    }

    private var featured: Game { GameCatalog.games[0] }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color(red: 0.05, green: 0.05, blue: 0.08)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        // 搜索
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .foregroundStyle(.secondary)
                            TextField("搜游戏", text: $searchText)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                            if !searchText.isEmpty {
                                Button { searchText = "" } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14))

                        // 精选
                        if category == .all && searchText.isEmpty && !showFavoritesOnly {
                            Button { selectedGame = featured } label: {
                                FeaturedCard(game: featured)
                            }
                            .buttonStyle(.plain)
                        }

                        // 分类
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(GameCategory.allCases) { c in
                                    Button { category = c } label: {
                                        Text(c.rawValue)
                                            .font(.system(size: 14, weight: .semibold))
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 8)
                                            .background(category == c ? Color.green : Color.white.opacity(0.08))
                                            .foregroundStyle(category == c ? .black : .white)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }

                        // 收藏开关
                        HStack {
                            Text(showFavoritesOnly ? "我的收藏" : "热门游戏")
                                .font(.system(size: 20, weight: .bold))
                            Spacer()
                            Button {
                                showFavoritesOnly.toggle()
                            } label: {
                                Label(showFavoritesOnly ? "全部" : "收藏", systemImage: showFavoritesOnly ? "heart.fill" : "heart")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(showFavoritesOnly ? .red : .secondary)
                            }
                        }

                        // 游戏网格
                        if filtered.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "gamecontroller")
                                    .font(.system(size: 40))
                                    .foregroundStyle(.secondary)
                                Text(showFavoritesOnly ? "还没有收藏" : "没有找到相关游戏")
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                                ForEach(filtered) { game in
                                    Button { selectedGame = game } label: {
                                        GameCard(game: game, isFav: favIds.contains(game.id)) {
                                            toggleFav(game)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("游戏商城")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(item: $selectedGame) { game in
                GameDetailView(game: game, isFav: favIds.contains(game.id), onToggleFav: { toggleFav(game) }) {
                    if game.playable {
                        selectedGame = nil
                        playingGame = game
                    } else {
                        toast = "「\(game.name)」即将上线，敬请期待"
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { toast = nil }
                    }
                }
            }
            .fullScreenCover(item: $playingGame) { game in
                PlayView(game: game)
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

    private func toggleFav(_ game: Game) {
        var set = favIds
        if set.contains(game.id) { set.remove(game.id) } else { set.insert(game.id) }
        favIdsString = set.sorted().joined(separator: ",")
    }
}

// MARK: - 精选卡片

struct FeaturedCard: View {
    let game: Game

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [game.topColor, game.bottomColor], startPoint: .topLeading, endPoint: .bottomTrailing)
            HStack {
                Spacer()
                Image(systemName: game.icon)
                    .font(.system(size: 110, weight: .bold))
                    .foregroundStyle(.white.opacity(0.25))
                    .padding(.trailing, 8)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("今日精选 · 可玩")
                    .font(.system(size: 12, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.black.opacity(0.35))
                    .clipShape(Capsule())
                Text(game.name)
                    .font(.system(size: 28, weight: .heavy))
                Text(game.desc)
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.85))
                    .lineLimit(2)
                HStack(spacing: 6) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                    Text(String(format: "%.1f", game.rating))
                        .fontWeight(.semibold)
                    Text("· \(game.players)人在玩")
                        .foregroundStyle(.white.opacity(0.8))
                }
                .font(.system(size: 13))
                Text("立即游玩")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 9)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .padding(.top, 4)
            }
            .padding(18)
        }
        .frame(maxWidth: .infinity, minHeight: 210)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

// MARK: - 游戏卡片

struct GameCard: View {
    let game: Game
    let isFav: Bool
    let onToggleFav: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                LinearGradient(colors: [game.topColor, game.bottomColor], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .frame(height: 110)
                Image(systemName: game.icon)
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                if !game.playable {
                    Text("即将上线")
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.55))
                        .clipShape(Capsule())
                        .padding(8)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(game.name)
                        .font(.system(size: 16, weight: .bold))
                        .lineLimit(1)
                    Spacer()
                    Button(action: onToggleFav) {
                        Image(systemName: isFav ? "heart.fill" : "heart")
                            .foregroundStyle(isFav ? .red : .secondary)
                    }
                    .frame(width: 30, height: 30)
                    .contentShape(Rectangle())
                }
                HStack(spacing: 4) {
                    Text(game.category.rawValue)
                    Text("·")
                    Image(systemName: "star.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(.yellow)
                    Text(String(format: "%.1f", game.rating))
                    Text("· \(game.players)人")
                }
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            }
            .padding(10)
        }
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - 游戏详情

struct GameDetailView: View {
    let game: Game
    let isFav: Bool
    let onToggleFav: () -> Void
    let onPlay: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ZStack {
                        LinearGradient(colors: [game.topColor, game.bottomColor], startPoint: .topLeading, endPoint: .bottomTrailing)
                            .frame(height: 220)
                        Image(systemName: game.icon)
                            .font(.system(size: 90, weight: .bold))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(game.name)
                                .font(.system(size: 26, weight: .heavy))
                            Spacer()
                            Button(action: onToggleFav) {
                                Image(systemName: isFav ? "heart.fill" : "heart")
                                    .font(.system(size: 22))
                                    .foregroundStyle(isFav ? .red : .secondary)
                            }
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                        }
                        HStack(spacing: 10) {
                            Label(game.category.rawValue, systemImage: "tag.fill")
                            Label(String(format: "%.1f", game.rating), systemImage: "star.fill")
                            Label("\(game.players)人在玩", systemImage: "person.2.fill")
                        }
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                        Text(game.desc)
                            .font(.system(size: 15))
                            .foregroundStyle(.white.opacity(0.85))
                        Button(action: onPlay) {
                            Text(game.playable ? "开始游戏" : "即将上线")
                                .font(.system(size: 17, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(game.playable ? Color.green : Color.white.opacity(0.15))
                                .foregroundStyle(game.playable ? .black : .secondary)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .padding(.top, 6)
                        if !game.playable {
                            Text("这个游戏还在制作中，先玩玩贪吃蛇吧。")
                                .font(.system(size: 13))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            .background(Color(red: 0.05, green: 0.05, blue: 0.08))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
