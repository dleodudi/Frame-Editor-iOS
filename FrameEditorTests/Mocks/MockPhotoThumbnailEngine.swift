//
//  MockPhotoThumbnailEngine.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/15/26.
//

import Foundation
import UIKit

@testable import FrameEditor

actor MockPhotoThumbnailEngine: PhotoThumbnailGenerating {

    private let result: [PhotoFilter: UIImage]

    private let delay: Duration

    private let shouldFail: Bool

    private(set) var generationCallCount = 0

    private(set) var receivedImages: [UIImage] = []

    private(set) var receivedPixelSizes: [Int] = []

    init(
        result: [PhotoFilter: UIImage],
        delay: Duration = .zero,
        shouldFail: Bool = false
    ) {

        self.result = result

        self.delay = delay

        self.shouldFail = shouldFail
    }

    func generateThumbnails(
        from image: UIImage,
        maxPixelSize: Int
    ) async throws -> [PhotoFilter: UIImage] {

        generationCallCount += 1

        receivedImages.append(image)

        receivedPixelSizes.append(maxPixelSize)

        if delay > .zero {

            try await Task.sleep(for: delay)
        }

        try Task.checkCancellation()

        if shouldFail {

            throw PhotoEditingError.renderingFailed
        }

        return result
    }
    
}
