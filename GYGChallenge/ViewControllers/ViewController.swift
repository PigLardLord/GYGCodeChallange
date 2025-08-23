//
// Copyright © 2024 GetYourGuide. All rights reserved.
//

import UIKit
import SwiftUI



class ViewController: UIViewController {
    private let viewModel: ReviewsListViewModel
    
    init?(
        coder: NSCoder,
        viewModel: ReviewsListViewModel,
        activityId : Int = 251502
    ) {
        self.viewModel = viewModel
        super.init(coder: coder)
        title = "Reviews for Activity ID \(activityId)"
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("use init?(coder: NSCoder,viewModel: ,activityId: Int) instead")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addReviewsViewController()
    }
    
    func addReviewsViewController() {
        let hostingController = UIHostingController(
            rootView: ReviewsListView(viewModel: viewModel)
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
