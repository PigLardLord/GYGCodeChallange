//
// Created on 23.08.25 using Swift 6.0
// Copyright © 2025 Cortado AG. All rights reserved.
//
        

import Testing
@testable import GYGChallenge


@MainActor
struct ReviewsListViewModelTests {

    @Test("initial state is idle: not loading, no error, empty reviews")
    func initialState_isIdle() async throws {
        let (_, repo) = makeSUT()
        
        await #expect(repo.getIsCalled == false)
    }
    
    @Test("ReviewsListViewModel set properly isLoading")
    func fetchReviews_sets_isLoading() async throws {
        let (sut, repo) = makeSUT()
        let page = ReviewPage(reviews: [], total: 0)
         
        await runFetch(sut, repo) {
            await repo.resumeWith(page: page)
        }
            
        #expect(sut.isLoading == false)
    }
    
    @Test("ReviewsListViewModel set error")
    func fetchReviews_withError_setsError() async throws {
        let (sut, repo) = makeSUT()
        let error = NetworkError.notFound
         
        await runFetch(sut, repo) {
            await repo.resumeWith(error: error)
        }
            
        #expect(sut.isLoading == false)
        #expect(sut.hasError == true)
    }

    @Test("fetch appends unique reviews preserving order")
    func fetchReviews_appendsUnique_preservesOrder() async throws {
        let (sut, repo) = makeSUT()
        let reviews: [Review] = [.unique(1), .unique(2), .unique(3)]
        let page = ReviewPage(reviews: reviews, total: 100)

        await runFetch(sut, repo) {
            await repo.resumeWith(page: page)
        }
        
        #expect(sut.reviews.map{$0.id} == [1,2,3])
    }

    @Test("pagination advances offset by server count even with duplicates")
    func fetchReviews_advancesOffsetByServerCount_evenWithDuplicates() async throws {
        let (sut, repo) = makeSUT()
        let reviews: [Review] = [.unique(1), .unique(2), .unique(2)]
        let page = ReviewPage(reviews: reviews, total: 100)
        
        await runFetch(sut, repo) {
            await repo.resumeWith(page: page)
        }
        
        #expect(sut.reviews.map{$0.id} == [1,2])
        #expect(sut.lastOffset == 3)
    }

    @Test("hasMore is true when totalCount is greater than current reviews count")
    func hasMore_true_whenTotalGreaterThanCount() async throws {
        let (sut, repo) = makeSUT()
        let reviews: [Review] = [.unique(1), .unique(2), .unique(3)]
        let page = ReviewPage(reviews: reviews, total: 100)

        await runFetch(sut, repo) {
            await repo.resumeWith(page: page)
        }
        
        #expect(sut.hasMore == true)
    }

    @Test("hasMore is false when totalCount equals current reviews count")
    func hasMore_false_whenTotalEqualsCount() async throws {
        let (sut, repo) = makeSUT()
        let reviews: [Review] = [.unique(1), .unique(2), .unique(3)]
        let page = ReviewPage(reviews: reviews, total: 3)

        await runFetch(sut, repo) {
            await repo.resumeWith(page: page)
        }
        
        #expect(sut.hasMore == false)
    }
    
    @Test("second fetch while loading does not call repository again (reentrancy guard)")
    func secondFetch_whileLoading_doesNotCallRepositoryAgain() async throws { }

    @Test("fetch after completion calls repository again with advanced offset")
    func fetch_afterCompletion_callsRepositoryWithAdvancedOffset() async throws { }

    @Test("fetch does not start when there is no more data (hasMore == false)")
    func fetch_whenNoMoreData_doesNotCallRepository() async throws { }

    @Test("cancellation is ignored: no error set, loading stops")
    func fetch_cancellationIgnored_noError_loadingStops() async throws { }

    @Test("error then retry: clears error and loads next page")
    func fetch_errorThenRetry_clearsError_andLoads() async throws { }

    //MARK: - helpers
    private func makeSUT() -> (sut: ReviewsListViewModel, repo: MockRepository) {
        let repo = MockRepository()
        let sut = ReviewsListViewModel(activityId: 00, repository: repo)
        return (sut, repo)
    }
    
    
    private func runFetch(_ sut: ReviewsListViewModel, _ repo: MockRepository, resumingAction: () async -> Void) async {
        let task = Task{ await sut.fetchReviews() }
        await repo.waitUntilGetIsCalled()
        
        #expect(sut.isLoading == true)
        await #expect(repo.getIsCalled == true)
        
        await resumingAction()
        await task.value
    }
    
}

extension Review {
    static func unique(_ id: Int) -> Review {
        return .init (
            activityId: 00,
            id: id,
            rating: 1
        )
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
