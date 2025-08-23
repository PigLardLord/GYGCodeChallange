//
// Created on 21.08.25 using Swift 6.0
// Copyright © 2025 Cortado AG. All rights reserved.
//
        
import Foundation

@MainActor
final class ReviewsListViewModel: ObservableObject {
    //MARK: - observables
    @Published private(set) var reviews: [Review]
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    //MARK: - private variables
    private var totalReviewsCount: Int?
    private(set) var lastOffset = 0
    private let activityId: Int
    private let repository: ReviewRepository
    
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
            try await tryIgnoringCancellation {
                let reviewPage = try await repository.getReviews(for: activityId, offset: lastOffset )
                totalReviewsCount = reviewPage.total
                self.reviews.appendUnique(contentOf: reviewPage.reviews)
                lastOffset += reviewPage.reviews.count
            }
        } catch {
            print("FetchReviews error:\(error)")
            errorMessage = error.localizedDescription
        }
    }
    
    private func tryIgnoringCancellation(_ action: () async throws -> Void ) async rethrows {
        do { try await action() }
        catch is CancellationError { } // ignore the cancellation
        catch let error as URLError where error.code == .cancelled { } // ignore the cancellation
    }
}
