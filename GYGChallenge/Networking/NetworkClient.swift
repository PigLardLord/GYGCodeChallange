//
// Copyright © 2024 GetYourGuide. All rights reserved.
//

import Foundation

enum NetworkError: Error, Equatable {
    case cancelled
    case noData
    case noInternet
    case notFound
    case timeout
    case underlying(_ error: NSError)
    case unknown
    case invalidResponseFormat
    case httpError(Int)
}

protocol NetworkTask {
    func resume()
    func suspend()
    func cancel()
}

extension URLSessionTask: NetworkTask { }


protocol NetworkClientProtocol {
    @discardableResult
    @available(*, deprecated, message: "Use async/await instead. e.g., run<ResponseBody: Decodable>(_:) async throws -> ResponseBody")
    func run<ResponseBody: Decodable>(
        _ request: URLRequest,
        completion: @escaping (Result<ResponseBody, NetworkError>) -> Void
    ) async -> NetworkTask
    
    func run<ResponseBody: Decodable>(_ request: URLRequest) async throws -> ResponseBody
}

protocol URLSessionProtocol {
    func dataTask(
        with request: URLRequest,
        completionHandler: @Sendable @escaping (
            Data?,
            URLResponse?,
            Error?
        )  -> Void
    ) -> URLSessionDataTask
    
    func data(for request: URLRequest, delegate: (any URLSessionTaskDelegate)?) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionProtocol {}

actor NetworkClient: NetworkClientProtocol {
    var jsonDecoder: JSONDecoder
    var urlSession: URLSessionProtocol
    
    init(
        jsonDecoder: JSONDecoder,
        urlSession: URLSessionProtocol = URLSession.shared
    ) {
        self.jsonDecoder = jsonDecoder
        self.urlSession = urlSession
    }
    
    @discardableResult
    func run<ResponseBody: Decodable>(
        _ request: URLRequest,
        completion: @escaping (Result<ResponseBody, NetworkError>) -> Void
    ) -> NetworkTask {

        debugPrint("\nHTTP Request: \(request.debugDescription)")

        let task = urlSession.dataTask(with: request) { [weak self, jsonDecoder] (data, response, error) in
            guard let self = self else { return }
            do {
                if let error = error as NSError? { throw error}
                let decodedResponse: ResponseBody = try Self.mapData(data, response: response, with: jsonDecoder)
                completion(.success(decodedResponse))
            }catch let error as NetworkError {
                completion(.failure(error))
            } catch {
                completion(.failure(.underlying(error as NSError)))
            }
        }
        
        task.resume()
        
        return task
    }
    
    func run<ResponseBody: Decodable>(_ request: URLRequest) async throws -> ResponseBody {
        let (data, response) = try await URLSession.shared.data(for: request)

        debugPrint("\nHTTP Request: \(request.debugDescription)")
        data.prettyPrintedJSONString.map {
            debugPrint("\nHTTP Response: \($0)")
        }
        
        return try Self.mapData(data, response: response, with: jsonDecoder)
        
    }
    
    private static func mapData<ResponseBody: Decodable>(_ data: Data?, response: URLResponse?, with decoder: JSONDecoder) throws -> ResponseBody {
        
        guard let data else {
            throw NetworkError.noData
        }

        guard let response = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponseFormat
        }
        
        guard (200..<300).contains(response.statusCode) else {
            throw NetworkError.httpError(response.statusCode)
        }
        
        return try decoder.decode(ResponseBody.self, from: data)
    }
}

private extension Data {
    var prettyPrintedJSONString: String? {
        guard
            let jsonObject = try? JSONSerialization.jsonObject(with: self, options: []) as? [String: Any],
            let data = try? JSONSerialization.data(withJSONObject: jsonObject, options: [.prettyPrinted])
        else {
            return "<invalid json string>"
        }

        return String(data: data, encoding: .utf8)
    }
}

private func debugPrint(_ message: String) {
#if DEBUG
    //TODO: -  replace this printing with a proper log with log level
    print(message)
#endif
}
