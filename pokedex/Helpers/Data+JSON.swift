//
//  Data+JSON.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import Foundation

extension Data {
    func decodeJson<T: Decodable>(
        _ type: T.Type = T.self,
        keyDecodingStratefy: JSONDecoder.KeyDecodingStrategy = .convertFromSnakeCase
    ) throws -> T {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = keyDecodingStratefy
        return try decoder.decode(type, from: self)
    }
}
