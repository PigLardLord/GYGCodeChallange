//
// Copyright © 2024 GetYourGuide. All rights reserved.
//

import SwiftUI

struct AuthorView: View {
    let authorInfo: AuthorInfo?
    let reviewID: Int

    private let reviewLabel: String
    private var authorImageUrl: URL? = nil

    init(authorInfo: AuthorInfo?, reviewID: Int) {
        self.authorInfo = authorInfo
        self.reviewID = reviewID

        var reviewedByContentText = authorInfo?.fullName ?? "Anonymous"
        if let country = authorInfo?.country {
            reviewedByContentText = "\(reviewedByContentText) - \(country)"
        }
        self.reviewLabel = reviewedByContentText
        if let photoUrlString = authorInfo?.photo(reviewID: reviewID) {
            authorImageUrl =  URL(string: photoUrlString)
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            if let authorImageUrl {
                AsyncImage(url: authorImageUrl) { image in
                    image.resizable()
                } placeholder: {
                    //TODO: - ask the ui to provide a placeholder or go for an sfsymbol one
                    EmptyView()
                }
                .frame(width: 44, height: 44)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("reviewed by")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(reviewLabel)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

#Preview {
    AuthorView(
        authorInfo: .init(
            fullName: "Max Mustermann",
            country: "Germany"
        ),
        reviewID: 1
    )
    AuthorView(
        authorInfo: .init(
            fullName: "John Doe",
            country: "United Kingdom"
        ),
        reviewID: 2
    )
}
