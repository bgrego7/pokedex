//
//  pokedexUITests.swift
//  pokedexUITests
//
//  Created by Branimir Gregov on 15.10.2025..
//

import XCTest

final class pokedexUITests: XCTestCase {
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
}
