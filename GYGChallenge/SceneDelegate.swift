//
// Copyright © 2024 GetYourGuide. All rights reserved.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private static var activityId = 251502

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        let navigationController = UINavigationController(
            rootViewController: Self.makeRootViewController()
        )
        
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = navigationController
        self.window = window
        window.makeKeyAndVisible()
    }

    //MARK: - factory methods
    private static func makeNetworkClient() -> NetworkClientProtocol {
        let jsonDecoder = JSONDecoder()
        jsonDecoder.dateDecodingStrategy = .iso8601
        return NetworkClient(jsonDecoder: jsonDecoder)
    }
    
    private static func makeReviewListViewModel() -> ReviewsListViewModel {
        ReviewsListViewModel(
            activityId: Self.activityId,
            repository: RemoteReviewRepository(
                networkClient: makeNetworkClient()
            )
        )
    }
    
    private static func makeRootViewController() -> ViewController {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        return storyboard.instantiateViewController(identifier: "ViewController") { coder in
            ViewController(
                coder: coder,
                viewModel: makeReviewListViewModel(),
                activityId: Self.activityId
            )
        }
    }

}

