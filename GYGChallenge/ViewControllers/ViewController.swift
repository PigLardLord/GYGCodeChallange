//
// Copyright © 2024 GetYourGuide. All rights reserved.
//

import UIKit
import SwiftUI

@MainActor
final class ReviewsListViewModel: ObservableObject {
    @Published var reviews: [Review]
    
    let activityId: Int
    
    var networkClient: NetworkClientProtocol
    
    init(reviews: [Review] = [], activityId: Int = 251502, networkClient: NetworkClientProtocol) {
        self.reviews = reviews
        self.activityId = activityId
        self.networkClient = networkClient
    }
    
    func fetchReviews() {
        _ = networkClient.run(
            URLRequest(url: EndPoints.activityReviews(activityId: activityId, offset: reviews.count).url)
        ) { (result: Result<ReviewsResponse, NetworkError>) in
            Task{ @MainActor in
                switch result {
                    case let.success(response):
                        self.reviews.append(contentsOf: response.reviews)
                        // Due to a bug in the API, duplicated reviews can be returned.
                        // better implementing an extension of Array to append the elements uniquely
                        self.reviews = self.reviews.uniqued()
                    case let .failure(error):
                        print(error)
                }
            }
        }
    }
    
    func loadMoreReviews(currentId: Int) {
        if reviews.last?.id == currentId {
            fetchReviews()
        }
    }

}

class ViewController: UIViewController {
    
    let activityId: Int = 251502
    
    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Reviews for Activity ID \(activityId)"
        addReviewsViewController()
    }

    
    var networkClient: NetworkClient = {
        let networkClient = NetworkClient()

        let jsonDecoder = JSONDecoder()
        jsonDecoder.dateDecodingStrategy = .iso8601
        networkClient.jsonDecoder = jsonDecoder

        return networkClient
    }()
    
    func addReviewsViewController() {
        let hostingController = UIHostingController(
            rootView: ReviewsListView(
                viewModel: ReviewsListViewModel(
                    networkClient: networkClient
                )
            )
        )
        
        addChild(hostingController)
        if let view = viewIfLoaded {
            view.addSubview(hostingController.view)
            hostingController.view.frame = view.bounds
            hostingController.view.pinEdges(to: view)
        }
        
        hostingController.didMove(toParent: self)
        
        
    }
}
