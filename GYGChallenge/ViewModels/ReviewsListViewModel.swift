//
// Created on 21.08.25 using Swift 6.0
// Copyright © 2025 Cortado AG. All rights reserved.
//
        
import Foundation

@MainActor
final class ReviewsListViewModel: ObservableObject {
    @Published var reviews: [Review]
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    var lastOffset = 0
    
    var hasError: Bool {
        get { errorMessage != nil   }
        set { errorMessage = nil }
    }
    
    let activityId: Int
    
    var repository: ReviewRepository
    
    init(reviews: [Review] = [], activityId: Int, repository: ReviewRepository) {
        self.reviews = reviews
        self.activityId = activityId
        self.repository = repository
    }
    
    func fetchReviews() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let remoteReviews = try await repository.getReviews(
                for: activityId,
                offset: lastOffset
            )
            
            self.reviews.appenduniquely(contentOf: remoteReviews)
            lastOffset = reviews.count
            
        } catch is CancellationError {
            //ignore the cancellations
        } catch let error as URLError where error.code == .cancelled {
            // Do nothing
        } catch {
            print("FetchReviews error:\(error)")
            errorMessage = error.localizedDescription
        }
    }
}
