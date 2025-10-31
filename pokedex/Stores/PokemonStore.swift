//
//  PokemonStore.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import Foundation
import OSLog

@Observable
class PokemonStore {
    private var httpClient: any HTTPClientProtocol
    private let logger = Logger(subsystem: "pokedex", category: "PokemonStore")
    
    init(httpClient: any HTTPClientProtocol) {
        self.httpClient = httpClient
    }
    
    func getPokemonList(limit: Int, offset: Int) async throws -> [PokemonSummary] {
        do {
            let response = try await httpClient.getPokemonList(limit: limit, offset: offset)
            return response.pokemon.map(PokemonSummary.init(dto:))
        } catch {
            logger.error("Failed to load pokemon list: \(error, privacy: .public)")
            throw mapError(error)
        }
    }
    
    func searchPokemon(query: String) async throws -> [PokemonSummary] {
        do {
            let response = try await httpClient.searchPokemon(query: query)
            return response.pokemon.map(PokemonSummary.init(dto:))
        } catch {
            logger.error("Failed to search pokemon: \(error, privacy: .public)")
            throw mapError(error)
        }
    }
    
    func getPokemon(id: Int) async throws -> PokemonDetails {
        do {
            guard let response = try await httpClient.getPokemon(id: id) else {
                logger.error("Pokemon with id \(id, privacy: .public) not found in response.")
                throw PokemonStoreError.notFound
            }
            
            guard let dto = response.pokemon.first, let details = PokemonDetails(dto: dto) else {
                logger.error("Pokemon detail payload missing or invalid for id \(id, privacy: .public).")
                throw PokemonStoreError.decoding(nil)
            }
            
            return details
        } catch let error as PokemonStoreError {
            throw error
        } catch {
            logger.error("Failed to fetch pokemon details: \(error, privacy: .public)")
            throw mapError(error)
        }
    }
}

extension PokemonStore {
    enum PokemonStoreError: LocalizedError, Identifiable {
        case connectivity(URLError)
        case configuration(String)
        case graphQL(messages: [String])
        case decoding(DecodingError?)
        case notFound
        case unknown(Error)
        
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
    }
}

private extension PokemonStore {
    func mapError(_ error: Error) -> PokemonStoreError {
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
