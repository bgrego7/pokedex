//
//  URLRequest+GraphQL.swift
//  pokedex
//
//  Created by Branimir Gregov on 22.10.2025..
//

import Foundation

extension URLRequest {
    enum GraphQLRequestError: Error {
        case missingGraphQLFile
    }
    
    static func graphQL(
        url: URL,
        operationName: String? = nil,
        queryFilename: String,
        variables: [String: Any]? = nil
    ) throws -> Self {
        guard let graphQueryFileUrl = Bundle.main.url(forResource: queryFilename, withExtension: "graphql") else {
            throw GraphQLRequestError.missingGraphQLFile
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/graphql-response+json, application/json;q=0.9", forHTTPHeaderField: "Accept")
        let query = try String(contentsOf: graphQueryFileUrl, encoding: .utf8)
        
        let jsonWithOptionals: [String: Any?] = [
            "query": query,
            "variables": variables,
            "operationName": operationName
        ]
        
        let json = jsonWithOptionals.compactMapValues(\.self)
    
        let data = try JSONSerialization.data(withJSONObject: json, options: [])
        request.httpBody = data
        
        return request
    }
}

// Alamofire
/*
extension Manager {
    func request<T: Query>(query: T, url: URL, completion: @escaping (Result<T.Response, Error>) -> ()) {
        request(url, method: .post, parameters: query.body).responseJSON {
            response in
            switch response.result {
            case .success: completion(.success(try! T.decodeResponse(response.data)))
            case .failure(let error): completion(.failure(error))
            }
        }
    }
}
 */
