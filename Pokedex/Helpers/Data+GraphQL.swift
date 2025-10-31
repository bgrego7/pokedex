//
//  Data+GraphQL.swift
//  pokedex
//
//  Created by Branimir Gregov on 22.10.2025..
//

import Foundation

extension Data {
    enum GraphQLError: Error {
        struct Error: Decodable {
            struct Location: Decodable {
                let line: Int
                let column: Int
            }
            
            let message: String
            let locations: [Location]?
        }
        
        case errors([Error])
        case noData
    }
    
    
    
    private struct GraphQLResponse<T: Decodable>: Decodable {
        let data: T?
        let errors: [GraphQLError.Error]?
    }
    
    func decodeGraphQL<T: Decodable>(_ type: T.Type = T.self) throws -> T {
        let decoder = JSONDecoder()
        let json = try decoder.decode(GraphQLResponse<T>.self, from: self)
        
        if let errors = json.errors {
            throw GraphQLError.errors(errors)
        } else if let data = json.data {
            return data
        } else {
            throw GraphQLError.noData
        }
    }
}
