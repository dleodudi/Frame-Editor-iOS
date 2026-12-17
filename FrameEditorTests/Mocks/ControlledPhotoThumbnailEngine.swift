//
//  ControlledPhotoThumbnailEngine.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/16/26.
//

import Foundation
import UIKit

@testable import FrameEditor

actor ControlledPhotoThumbnailEngine:
    PhotoThumbnailGenerating {

    private var nextRequestID = 0

    private var pendingRequests: [
        Int: CheckedContinuation<
            [PhotoFilter: UIImage],
            Error
        >
    ] = [:]

    private var requestWaiters: [
        Int: CheckedContinuation<Void, Never>
    ] = [:]

    private(set) var generationCallCount = 0

    func generateThumbnails(
        from image: UIImage,
        maxPixelSize: Int
    ) async throws -> [PhotoFilter: UIImage] {

        let requestID = nextRequestID

        nextRequestID += 1

        generationCallCount += 1

        return try await withCheckedThrowingContinuation {
            continuation in

            pendingRequests[requestID] = continuation

            requestWaiters
                .removeValue(forKey: requestID)?
                .resume()
        }
    }

    func waitForRequest(_ requestID: Int) async {

        if pendingRequests[requestID] != nil {

            return
        }

        await withCheckedContinuation { continuation in

            requestWaiters[requestID] = continuation
        }
    }

    func completeRequest(
        _ requestID: Int,
        with thumbnails: [PhotoFilter: UIImage]
    ) {

        pendingRequests
            .removeValue(forKey: requestID)?
            .resume(returning: thumbnails)
    }

    func failRequest(_ requestID: Int) {

        pendingRequests
            .removeValue(forKey: requestID)?
            .resume(
                throwing: PhotoEditingError.renderingFailed
            )
    }
    
}
