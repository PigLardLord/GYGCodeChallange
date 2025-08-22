//
// Created on 21.08.25 using Swift 6.0
// Copyright © 2025 Cortado AG. All rights reserved.
//

import Foundation

protocol ReviewRepository {
    func getReviews(for activityId: Int, offset: Int) async throws -> (
        reviews: [Review],
        totalAmount: Int
    )
}

final class RemoteReviewRepository: ReviewRepository {
    let networkClient: NetworkClientProtocol
    
    init(networkClient: NetworkClientProtocol) {
        self.networkClient = networkClient
    }
    
    func getReviews(for activityId: Int, offset: Int) async throws -> (
        reviews: [Review],
        totalAmount: Int
    ) {
        let reviewsEndpoint = EndPoints.activityReviews(activityId: activityId, offset: offset).url
        let responseBody: ReviewsResponse = try await self.networkClient.run(URLRequest(url: reviewsEndpoint))
        return (responseBody.reviews, responseBody.totalCount)
    }
}
