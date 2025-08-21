//
//  ReviewsListView.swift
//  GYGChallenge
//
//  Created by Joseph El Mallah on 28.10.2024.
//

import SwiftUI

public struct ReviewsListView: View {
    @ObservedObject var viewModel: ReviewsListViewModel

    public var body: some View {
        List(viewModel.reviews, id: \.id) { review in
            ReviewView(review: review)
                .onAppear {
                    viewModel.loadMoreReviews(currentId: review.id)
                }
        }
        .task {
            await viewModel.fetchReviews()
        }
    }
}
