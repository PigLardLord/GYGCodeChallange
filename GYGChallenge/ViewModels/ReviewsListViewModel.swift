//
// Created on 21.08.25 using Swift 6.0
// Copyright © 2025 Cortado AG. All rights reserved.
//
        
import Foundation

@MainActor
final class ReviewsListViewModel: ObservableObject {
    //MARK: - observables
    @Published var reviews: [Review]
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    //MARK: - private variables
    private var totalReviewsCount: Int?
    private var lastOffset = 0
    private let activityId: Int
    private var repository: ReviewRepository
    
    //MARK: - Computed properties
    var hasMore: Bool {
        guard let totalReviewsCount else {return true}
        return reviews.count < totalReviewsCount
    }
    
    var hasError: Bool {
        get { errorMessage != nil   }
        set { errorMessage = nil }
    }
    
    //MARK: - initilaizers
    init(reviews: [Review] = [], activityId: Int, repository: ReviewRepository) {
        self.reviews = reviews
        self.activityId = activityId
        self.repository = repository
    }
    
    //MARK: - actions
    func fetchReviews() async {
        guard !isLoading, hasMore else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let (remoteReviews, total) = try await repository.getReviews(
                for: activityId,
                offset: lastOffset
            )
            totalReviewsCount = total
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
