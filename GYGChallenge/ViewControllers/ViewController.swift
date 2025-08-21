//
// Copyright © 2024 GetYourGuide. All rights reserved.
//

import UIKit
import SwiftUI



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
                    activityId: activityId,
                    repository: RemoteReviewRepository(
                        networkClient: networkClient
                    )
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
