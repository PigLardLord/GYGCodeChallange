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
    func run<ResponseBody: Decodable>(
        _ request: URLRequest,
        completion: @escaping (Result<ResponseBody, NetworkError>) -> Void
    ) -> NetworkTask
}

protocol AsyncNetworkClientProtocol {
    func run<ResponseBody: Decodable>(_ request: URLRequest) async throws -> ResponseBody
}

protocol URLSessionProtocol {
    func dataTask(
        with request: URLRequest,
        completionHandler: @Sendable @escaping (
            Data?,
            URLResponse?,
            Error?
        ) -> Void
    ) -> URLSessionDataTask
}

extension URLSession: URLSessionProtocol {}

class NetworkClient: NetworkClientProtocol {
    var jsonDecoder = JSONDecoder()
    var urlSession: URLSessionProtocol = URLSession.shared

    @discardableResult
    func run<ResponseBody: Decodable>(
        _ request: URLRequest,
        completion: @escaping (Result<ResponseBody, NetworkError>) -> Void
    ) -> NetworkTask {
        #if DEBUG
        print("\nHTTP Request: \(request.debugDescription)")
        #endif
        let task = urlSession.dataTask(with: request) { (data, response, error) in
            guard
                let _ = (response as? HTTPURLResponse)?.statusCode
            else {
                completion(.failure(.unknown))
                return
            }

            do {
                if let data = data {
                    #if DEBUG
                    data.prettyPrintedJSONString.map {
                        print("\nHTTP Response: \($0)")
                    }
                    #endif
                    let decodedResponse = try self.jsonDecoder.decode(
                        ResponseBody.self,
                        from: data
                    )
                    completion(.success(decodedResponse))
                } else {
                    completion(.failure(.noData))
                }
            } catch let error {
                completion(.failure(.underlying(error as NSError)))
            }
        }
        task.resume()

        return task
    }
}

extension NetworkClient: AsyncNetworkClientProtocol {
    func run<ResponseBody: Decodable>(_ request: URLRequest) async throws -> ResponseBody {
        let (data, response) = try await URLSession.shared.data(for: request)
        #if DEBUG
        //TODO: -  replace this printing with a proper log with log level
        print("\nHTTP Request: \(request.debugDescription)")
        data.prettyPrintedJSONString.map {
            print("\nHTTP Response: \($0)")
        }
        #endif
        guard let response = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponseFormat
        }
        
        guard (200..<300).contains(response.statusCode) else {
            throw NetworkError.httpError(response.statusCode)
        }
        
        return try jsonDecoder.decode(ResponseBody.self, from: data)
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
