import XCTest
@testable import GameMall

final class GameMallTests: XCTestCase {

    func testCatalogHasTwelveGamesAndExactlyOnePlayable() {
        XCTAssertEqual(GameCatalog.games.count, 12)
        XCTAssertEqual(GameCatalog.playable.count, 1)
        XCTAssertEqual(GameCatalog.playable.first?.id, "snake")
    }

    func testPlayableGameIsSnake() {
        let snake = GameCatalog.games.first { $0.id == "snake" }
        XCTAssertNotNil(snake)
        XCTAssertTrue(snake!.playable)
        XCTAssertEqual(snake!.category, .arcade)
    }

    func testFilterByCategory() {
        let arcade = GameCatalog.filtered(games: GameCatalog.games, query: "", category: .arcade)
        XCTAssertFalse(arcade.isEmpty)
        XCTAssertTrue(arcade.allSatisfy { $0.category == .arcade })
        XCTAssertTrue(arcade.contains { $0.id == "snake" })
    }

    func testFilterByQuery() {
        let results = GameCatalog.filtered(games: GameCatalog.games, query: "贪吃", category: .all)
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.id, "snake")
    }

    func testFilterEmptyQueryReturnsAll() {
        let results = GameCatalog.filtered(games: GameCatalog.games, query: "", category: .all)
        XCTAssertEqual(results.count, GameCatalog.games.count)
    }

    func testSnakeHTMLExistsInBundle() {
        let url = Bundle.main.url(forResource: "snake", withExtension: "html")
        XCTAssertNotNil(url, "snake.html 必须打包进 App")
        if let url {
            let content = try? String(contentsOf: url, encoding: .utf8)
            XCTAssertTrue(content?.contains("贪吃") == true)
            XCTAssertTrue(content?.contains("<canvas") == true)
        }
    }

    func testFormatCount() {
        XCTAssertEqual(formatCount(96400), "9.6万")
        XCTAssertEqual(formatCount(999), "999")
        XCTAssertEqual(formatCount(10000), "1.0万")
    }

    func testStoreLikeToggle() {
        let store = Store()
        let game = GameCatalog.games[0]
        let base = store.likeCount(for: game)
        store.toggleLike(game: game)
        XCTAssertEqual(store.likeCount(for: game), base + 1)
        XCTAssertTrue(store.likedGameIds.contains(game.id))
        store.toggleLike(game: game)
        XCTAssertEqual(store.likeCount(for: game), base)
    }

    func testStoreFavAndPlayed() {
        let store = Store()
        let game = GameCatalog.games[0]
        store.toggleFav(game: game)
        XCTAssertTrue(store.favIds.contains(game.id))
        store.markPlayed(game.id)
        store.markPlayed(GameCatalog.games[1].id)
        XCTAssertEqual(store.playedIds.first, GameCatalog.games[1].id)
        store.markPlayed(game.id)
        XCTAssertEqual(store.playedIds.first, game.id)
        XCTAssertTrue(store.playedIds.contains(GameCatalog.games[1].id))
    }

    func testStoreAddCommentAndLike() {
        let store = Store()
        let game = GameCatalog.games[0]
        let before = (store.comments[game.id] ?? []).count
        store.addComment(gameId: game.id, text: "测试评论")
        let list = store.comments[game.id] ?? []
        XCTAssertEqual(list.count, before + 1)
        XCTAssertEqual(list.first?.text, "测试评论")
        let comment = list.first!
        store.toggleCommentLike(gameId: game.id, comment: comment)
        XCTAssertEqual(store.comments[game.id]?.first?.likes, comment.likes + 1)
        store.toggleCommentLike(gameId: game.id, comment: comment)
        XCTAssertEqual(store.comments[game.id]?.first?.likes, comment.likes)
    }

    func testSeedCommentsExistForEveryGame() {
        let seeds = Store.seedComments()
        for game in GameCatalog.games {
            XCTAssertFalse(seeds[game.id]?.isEmpty == true, "\(game.id) 应该有种子评论")
        }
    }
}
