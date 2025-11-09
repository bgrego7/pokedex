//
//  PokedexUITests.swift
//  pokedexUITests
//
//  Created by Branimir Gregov on 15.10.2025..
//

import XCTest

final class PokedexUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments.append("--use-preview-http-client")
    }

    override func tearDownWithError() throws {
        app = nil
    }

    func testEvolutionChainDisplaysThreeEntries() {
        app.launch()
        
        let bulbasaurButton = app.buttons["#001, Bulbasaur"]
        XCTAssertTrue(bulbasaurButton.waitForExistence(timeout: 5))
        bulbasaurButton.tap()
                
        XCTAssertTrue(app.buttons["evolution-card"].waitForExistence(timeout: 5))
        let evolutionCardQuery = app.buttons.matching(identifier: "evolution-card")
        XCTAssertEqual(evolutionCardQuery.count, 3)
    }
    
    func testPaginationLoadsNextPage() {
        app.launch()
        
        XCTAssertTrue(app.buttons["#001, Bulbasaur"].waitForExistence(timeout: 5))
        
        let target = app.buttons["#025, Pikachu"]
        var attempts = 0
        while !target.exists && attempts < 6 {
            app.swipeUp()
            attempts += 1
        }
        
        XCTAssertTrue(target.waitForExistence(timeout: 5))
    }
    
    func testDetailsScreenShowsCoreStats() {
        app.launch()
        
        let bulbasaurButton = app.buttons["#001, Bulbasaur"]
        XCTAssertTrue(bulbasaurButton.waitForExistence(timeout: 5))
        bulbasaurButton.tap()
        
        let weightLabel = app.staticTexts["Weight"]
        XCTAssertTrue(weightLabel.waitForExistence(timeout: 5))
        
        let grassBadge = app.staticTexts["Grass"]
        XCTAssertTrue(grassBadge.waitForExistence(timeout: 5))
        
        let statsLabel = app.staticTexts["Sp. Att"]
        XCTAssertTrue(statsLabel.waitForExistence(timeout: 5))
    }
    
    func testItemsTabLoadsAndOpensDetail() {
        app.launch()
        
        let itemsTab = app.tabBars.buttons["Items"]
        XCTAssertTrue(itemsTab.waitForExistence(timeout: 5))
        itemsTab.tap()
        
        let masterBall = app.staticTexts["Master Ball"]
        XCTAssertTrue(masterBall.waitForExistence(timeout: 5))
        masterBall.tap()
        
        let itemEffect = app.staticTexts["Catches a wild Pokémon every time."]
        XCTAssertTrue(itemEffect.waitForExistence(timeout: 5))
    }
    
    func testSearchTabFindsPokemonAndItem() {
        app.launch()
        
        let searchTab = app.tabBars.buttons["Search"]
        XCTAssertTrue(searchTab.waitForExistence(timeout: 5))
        searchTab.tap()
        
        let searchField = app.searchFields.firstMatch
        XCTAssertTrue(searchField.waitForExistence(timeout: 5))
        searchField.tap()
        searchField.typeText("1")
        
        let bulbasaurButton = app.buttons["#001, Bulbasaur"]
        XCTAssertTrue(bulbasaurButton.waitForExistence(timeout: 5))
        
        let masterBall = app.staticTexts["Master Ball"]
        XCTAssertTrue(masterBall.waitForExistence(timeout: 5))
    }
}
