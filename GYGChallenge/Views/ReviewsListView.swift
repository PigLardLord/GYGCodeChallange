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
        List {
            ForEach(viewModel.reviews, id: \.id) { review in
                ReviewView(review: review)
            }
            HStack{
                Spacer()
                ProgressView()
                Spacer()
            }
            .task(id: viewModel.lastOffset) {
                await viewModel.fetchReviews()
            }
        }
        .alert("Error", isPresented: $viewModel.hasError) {
            Button(role: .cancel) {
                // Handle the deletion.
            } label: {
                Text(viewModel.errorMessage ?? "A generic error occurrewd")
            }
            Button("Retry") {
                Task{
                    await viewModel.fetchReviews()
                }
            }
        }
    }
}
