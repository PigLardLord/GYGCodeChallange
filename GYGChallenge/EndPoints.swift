//
// Created on 21.08.25 using Swift 6.0
// Copyright © 2025 Cortado AG. All rights reserved.
//
        
import Foundation

fileprivate let baseurl = "https://travelers-api.getyourguide.com/"

enum EndPoints {
    case activityReviews(activityId: Int, offset: Int)
     
    var url: URL {
         switch self {
             case .activityReviews(activityId: let activityId, offset: let offset):
                 return URL(
                    string: "\(baseurl)activities/\(activityId)/reviews?offset=\(offset)"
                 )!
         }
     }
}
