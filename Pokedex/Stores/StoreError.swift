//
//  PokemonStoreError.swift
//  Pokedex
//
//  Created by Branimir Gregov on 07.11.2025..
//

import Foundation

enum StoreError: LocalizedError, Identifiable {
    case connectivity(URLError)
    case configuration(String)
    case graphQL(messages: [String])
    case decoding(DecodingError?)
    case notFound
    case unknown(any Error)
    
    var id: String {
        switch self {
        case .connectivity(let error):
            return "connectivity-\(error.code.rawValue)"
        case .configuration(let message):
            return "configuration-\(message)"
        case .graphQL(let messages):
            return "graphql-\(messages.joined(separator: "-"))"
        case .decoding:
            return "decoding"
        case .notFound:
            return "notFound"
        case .unknown(let error):
            return "unknown-\(error.localizedDescription)"
        }
    }
    
    var errorDescription: String? {
        switch self {
        case .connectivity:
            return "We couldn’t reach the Pokémon service. Check your connection and try again."
        case .configuration(let message):
            return message
        case .graphQL(let messages):
            return messages.joined(separator: "\n")
        case .decoding(let error):
            if let error {
                return "We ran into an unexpected response: \(error.localizedDescription)"
            }
            return "We ran into an unexpected response."
        case .notFound:
            return "That Pokémon doesn’t seem to exist."
        case .unknown:
            return "Something went wrong. Please try again later."
        }
    }
    
    static func mapError(_ error: any Error) -> StoreError {
        if let urlError = error as? URLError {
            return .connectivity(urlError)
        }
        
        if let decodingError = error as? DecodingError {
            return .decoding(decodingError)
        }
        
        if let graphQLError = error as? Data.GraphQLError {
            switch graphQLError {
            case .errors(let issues):
                let messages = issues.map(\.message)
                return .graphQL(messages: messages)
            case .noData:
                return .configuration("The server returned an empty response.")
            }
        }
        
        if let requestError = error as? URLRequest.GraphQLRequestError {
            switch requestError {
            case .missingGraphQLFile:
                return .configuration("GraphQL query file is missing from the app bundle.")
            }
        }
        
        return .unknown(error)
    }
}
