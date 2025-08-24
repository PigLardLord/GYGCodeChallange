//
// Created on 21.08.25 using Swift 6.0
// Copyright © 2025 Cortado AG. All rights reserved.
//

import Foundation

struct ReviewPage {
    let reviews: [Review]
    let total: Int
}

protocol ReviewRepository {
    func getReviews(for activityId: Int, offset: Int) async throws -> ReviewPage
}

final class RemoteReviewRepository: ReviewRepository {
    private let networkClient: NetworkClientProtocol
    
    init(networkClient: NetworkClientProtocol) {
        self.networkClient = networkClient
    }
    
    func getReviews(for activityId: Int, offset: Int) async throws -> ReviewPage {
        let reviewsEndpoint = EndPoints.activityReviews(activityId: activityId, offset: offset).url
        let responseBody: ReviewsResponse = try await self.networkClient.run(URLRequest(url: reviewsEndpoint))
        return ReviewPage(reviews: responseBody.reviews, total: responseBody.totalCount)
    }
}
