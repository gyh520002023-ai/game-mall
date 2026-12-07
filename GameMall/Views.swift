import SwiftUI

// MARK: - 按压缩放动效

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - 点赞按钮（带弹跳动效）

struct LikeButton: View {
    let liked: Bool
    let count: Int
    let action: () -> Void

    @State private var pop = false

    var body: some View {
        Button(action: {
            action()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
                pop = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { pop = false }
        }) {
            HStack(spacing: 5) {
                Image(systemName: liked ? "heart.fill" : "heart")
                    .font(.system(size: 18))
                    .foregroundStyle(liked ? .red : .white)
                    .scaleEffect(pop ? 1.45 : 1.0)
                Text(formatCount(count))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(liked ? Color.red.opacity(0.25) : Color.white.opacity(0.12))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 底部导航

struct ContentView: View {
    @EnvironmentObject private var store: Store
    @State private var tab = 0
    @State private var selectedGame: Game? = nil
    @State private var playingGame: Game? = nil

    var body: some View {
        TabView(selection: $tab) {
            HomeView(onSelect: { selectedGame = $0 })
                .tabItem { Label("首页", systemImage: "house.fill") }
                .tag(0)
            CategoryView(onSelect: { selectedGame = $0 })
                .tabItem { Label("分类", systemImage: "square.grid.2x2.fill") }
                .tag(1)
            FavoritesView(onSelect: { selectedGame = $0 })
                .tabItem { Label("收藏", systemImage: "heart.fill") }
                .tag(2)
            ProfileView()
                .tabItem { Label("我的", systemImage: "person.fill") }
                .tag(3)
        }
        .preferredColorScheme(.dark)
        .tint(.green)
        .sheet(item: $selectedGame) { game in
            GameDetailView(game: game) {
                selectedGame = nil
                playingGame = game
            }
            .environmentObject(store)
        }
        .fullScreenCover(item: $playingGame) { game in
            PlayView(game: game)
                .environmentObject(store)
        }
    }
}

// MARK: - 首页

struct HomeView: View {
    var onSelect: (Game) -> Void

    @EnvironmentObject private var store: Store
    @State private var searchText = ""
    @State private var category: GameCategory = .all

    private var filtered: [Game] {
        GameCatalog.filtered(games: GameCatalog.games, query: searchText, category: category)
    }

    private var featured: Game { GameCatalog.games[0] }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.05, blue: 0.08).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                            TextField("搜游戏", text: $searchText)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                            if !searchText.isEmpty {
                                Button { searchText = "" } label: {
                                    Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding(12)
                        .background(Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14))

                        if category == .all && searchText.isEmpty {
                            Button { onSelect(featured) } label: {
                                FeaturedCard(game: featured)
                            }
                            .buttonStyle(ScaleButtonStyle())
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(GameCategory.allCases) { c in
                                    Button { withAnimation(.spring(response: 0.3)) { category = c } } label: {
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

                        Text("热门游戏")
                            .font(.system(size: 20, weight: .bold))

                        if filtered.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "gamecontroller").font(.system(size: 40)).foregroundStyle(.secondary)
                                Text("没有找到相关游戏").foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                                ForEach(filtered) { game in
                                    Button { onSelect(game) } label: {
                                        GameCard(game: game)
                                    }
                                    .buttonStyle(ScaleButtonStyle())
                                }
                            }
                            .animation(.easeInOut(duration: 0.25), value: filtered.map(\.id))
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
        }
    }
}

// MARK: - 分类页

struct CategoryView: View {
    var onSelect: (Game) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.05, blue: 0.08).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        ForEach(GameCategory.allCases.filter { $0 != .all }) { c in
                            let games = GameCatalog.games.filter { $0.category == c }
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(c.rawValue).font(.system(size: 19, weight: .bold))
                                    Text("\(games.count) 款").font(.system(size: 13)).foregroundStyle(.secondary)
                                    Spacer()
                                }
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(games) { game in
                                            Button { onSelect(game) } label: {
                                                GameCard(game: game)
                                                    .frame(width: 168)
                                            }
                                            .buttonStyle(ScaleButtonStyle())
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("分类")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

// MARK: - 收藏页

struct FavoritesView: View {
    var onSelect: (Game) -> Void

    @EnvironmentObject private var store: Store

    private var favGames: [Game] {
        GameCatalog.games.filter { store.favIds.contains($0.id) }
    }
    private var likedGames: [Game] {
        GameCatalog.games.filter { store.likedGameIds.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.05, blue: 0.08).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        if favGames.isEmpty && likedGames.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "heart").font(.system(size: 44)).foregroundStyle(.secondary)
                                Text("还没有收藏或点赞")
                                    .font(.system(size: 16, weight: .semibold))
                                Text("在游戏详情里点爱心收藏，点赞支持你喜欢的游戏")
                                    .font(.system(size: 14))
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 60)
                        } else {
                            if !favGames.isEmpty {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("我的收藏").font(.system(size: 19, weight: .bold))
                                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                                        ForEach(favGames) { game in
                                            Button { onSelect(game) } label: { GameCard(game: game) }
                                                .buttonStyle(ScaleButtonStyle())
                                        }
                                    }
                                }
                            }
                            if !likedGames.isEmpty {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("我点赞的").font(.system(size: 19, weight: .bold))
                                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                                        ForEach(likedGames) { game in
                                            Button { onSelect(game) } label: { GameCard(game: game) }
                                                .buttonStyle(ScaleButtonStyle())
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("收藏")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

// MARK: - 精选卡片

struct FeaturedCard: View {
    let game: Game
    @State private var float = false

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [game.topColor, game.bottomColor], startPoint: .topLeading, endPoint: .bottomTrailing)
            HStack {
                Spacer()
                Image(systemName: game.icon)
                    .font(.system(size: 110, weight: .bold))
                    .foregroundStyle(.white.opacity(0.25))
                    .offset(y: float ? -8 : 8)
                    .animation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true), value: float)
                    .padding(.trailing, 8)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("今日精选 · 可玩")
                    .font(.system(size: 12, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.black.opacity(0.35))
                    .clipShape(Capsule())
                Text(game.name).font(.system(size: 28, weight: .heavy))
                Text(game.desc).font(.system(size: 14)).foregroundStyle(.white.opacity(0.85)).lineLimit(2)
                HStack(spacing: 6) {
                    Image(systemName: "star.fill").foregroundStyle(.yellow)
                    Text(String(format: "%.1f", game.rating)).fontWeight(.semibold)
                    Text("· \(game.players)人在玩").foregroundStyle(.white.opacity(0.8))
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
        .onAppear { float = true }
    }
}

// MARK: - 游戏卡片

struct GameCard: View {
    let game: Game
    @EnvironmentObject private var store: Store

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
                    Button { withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) { store.toggleFav(game: game) } } label: {
                        Image(systemName: store.favIds.contains(game.id) ? "heart.fill" : "heart")
                            .foregroundStyle(store.favIds.contains(game.id) ? .red : .secondary)
                    }
                    .frame(width: 30, height: 30)
                    .contentShape(Rectangle())
                }
                HStack(spacing: 4) {
                    Text(game.category.rawValue)
                    Text("·")
                    Image(systemName: "star.fill").font(.system(size: 10)).foregroundStyle(.yellow)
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
