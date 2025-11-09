//
//  StoreErrorTests.swift
//  PokedexTests
//
//  Created by Branimir Gregov on 12.11.2025..
//

import XCTest
@testable import Pokedex

final class StoreErrorTests: XCTestCase {
    func test_mapError_whenGraphQLFileMissing_returnsConfigurationError() {
        let mapped = StoreError.mapError(URLRequest.GraphQLRequestError.missingGraphQLFile)
        guard case .configuration(let message) = mapped else {
            return XCTFail("Expected configuration error, got \(mapped)")
        }
        XCTAssertTrue(message.contains("GraphQL"))
    }
    
    func test_mapError_whenGraphQLErrorsProvided_returnsGraphQLError() {
        let gqlError = Data.GraphQLError.Error(message: "Failure", locations: nil)
        let mapped = StoreError.mapError(Data.GraphQLError.errors([gqlError]))
        guard case .graphQL(let messages) = mapped else {
            return XCTFail("Expected graphQL error, got \(mapped)")
        }
        XCTAssertEqual(messages, ["Failure"])
    }
}
