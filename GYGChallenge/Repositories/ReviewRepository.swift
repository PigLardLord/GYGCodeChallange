//
// Created on 21.08.25 using Swift 6.0
// Copyright © 2025 Cortado AG. All rights reserved.
//

import Foundation

protocol ReviewRepository {
    func getReReviews(for activityId: Int, offset: Int) async throws -> [Review]
}

final class RemoteReviewRepository: ReviewRepository {
    let networkClient: AsyncNetworkClientProtocol
    
    init(networkClient: AsyncNetworkClientProtocol) {
        self.networkClient = networkClient
    }
    
    func getReReviews(for activityId: Int, offset: Int) async throws -> [Review] {
        let reviewsEndpoint = EndPoints.activityReviews(activityId: activityId, offset: offset).url
        let responseBody: ReviewsResponse = try await self.networkClient.run(URLRequest(url: reviewsEndpoint))
        return responseBody.reviews
    }
}
