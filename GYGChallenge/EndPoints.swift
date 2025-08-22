//
// Created on 21.08.25 using Swift 6.0
// Copyright © 2025 Cortado AG. All rights reserved.
//
        
import Foundation

fileprivate let baseurl = "https://travelers-api.getyourguide.com/"

enum EndPoints {
    case activityReviews(activityId: Int, offset: Int)
    case photo(reviewID: Int)
     
    var stringUrl: String {
        switch self {
            case .activityReviews(activityId: let activityId, offset: let offset):
                return "\(baseurl)activities/\(activityId)/reviews?offset=\(offset)"
            case .photo(reviewID: let reviewID):
                return "https://picsum.photos/300/300?lock=\(reviewID)"
         }
     }
    
    var url: URL {
        return URL(string: stringUrl)!
    }
}
