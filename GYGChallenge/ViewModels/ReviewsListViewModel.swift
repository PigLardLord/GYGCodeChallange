//
// Created on 21.08.25 using Swift 6.0
// Copyright © 2025 Cortado AG. All rights reserved.
//
        
import Foundation

@MainActor
final class ReviewsListViewModel: ObservableObject {
    @Published var reviews: [Review]
    
    let activityId: Int
    
    var repository: ReviewRepository
    
    init(reviews: [Review] = [], activityId: Int, repository: ReviewRepository) {
        self.reviews = reviews
        self.activityId = activityId
        self.repository = repository
    }
    
    func fetchReviews() async {
        do {
            let remoteReviews = try await repository.getReviews(
                for: activityId,
                offset: reviews.count
            )
            
            self.reviews.appenduniquely(contentOf: remoteReviews)
            
        } catch {
            print("FetchReviews error:\(error)")
            //TODO: - handle error here
        }
    }
    
    func loadMoreReviews(currentId: Int) {
        if reviews.last?.id == currentId {
            Task {
                await fetchReviews()
            }
            
        }
    }

}
