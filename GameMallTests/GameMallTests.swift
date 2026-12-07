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
}
