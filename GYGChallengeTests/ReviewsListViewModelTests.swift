//
// Created on 23.08.25 using Swift 6.0
// Copyright © 2025 Cortado AG. All rights reserved.
//
        

import Testing
@testable import GYGChallenge


@MainActor
struct ReviewsListViewModelTests {

    @Test("ReviewsListViewModel init, does not call data fetching")
    func init_doesNotCallFetch() async throws {
        let repo = MockRepository()
        let _ = ReviewsListViewModel(activityId: 00, repository: repo)
        
        await #expect(repo.getIsCalled == false)
    }
    
    @Test("ReviewsListViewModel set properly isLoading")
    func fetchReviews_sets_isLoading() async throws {
        let repo = MockRepository()
        let sut = ReviewsListViewModel(activityId: 00, repository: repo)
        let page = ReviewPage(reviews: [], total: 0)
         
        let task = Task{ await sut.fetchReviews() }
        await repo.waitUntilGetIsCalled()
        
        #expect(sut.isLoading == true)
        await #expect(repo.getIsCalled == true)
        
        await repo.resumeWith(page: page)
        await task.value
            
        #expect(sut.isLoading == false)
    }
    
    @Test("ReviewsListViewModel set error")
    func fetchReviews_withError_setsError() async throws {
        let repo = MockRepository()
        let sut = ReviewsListViewModel(activityId: 00, repository: repo)
        let error = NetworkError.notFound
         
        let task = Task{ await sut.fetchReviews() }
        await repo.waitUntilGetIsCalled()
        
        #expect(sut.isLoading == true)
        await #expect(repo.getIsCalled == true)
        
        await repo.resumeWith(error: error)
        await task.value
            
        #expect(sut.isLoading == false)
        #expect(sut.hasError == true)
    }
}


actor MockRepository: ReviewRepository {
    var getIsCalled = false
    private var continuation: CheckedContinuation<ReviewPage, Error>?
    private var getContinuation: CheckedContinuation<Void, Never>?
    
    private let page = ReviewPage(reviews: [], total: 0)
    
    func getReviews(for activityId: Int, offset: Int) async throws -> GYGChallenge.ReviewPage {
        getIsCalled = true
        getContinuation?.resume()
        getContinuation = nil
        return try await withCheckedThrowingContinuation { cont in
            continuation = cont
        }
    }
    
    func waitUntilGetIsCalled() async {
        if getIsCalled { return }
        return await withCheckedContinuation { continuation in
            getContinuation = continuation
        }
    }
    
    func resumeWith(page: ReviewPage) {
        continuation?.resume(returning: page)
        continuation = nil
    }

    func resumeWith(error: Error) {
        continuation?.resume(throwing: error)
        continuation = nil
    }
}
