//
//  ControlledPhotoEditingEngine.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/16/26.
//

import Foundation
import UIKit

@testable import FrameEditor

actor ControlledPhotoEditingEngine: PhotoEditing {

    /// Continuation이란?
    /// Continuation은 중단된 비동기 함수의 실행을 나중에 다시 이어갈 수 있도록 해주는 객체다
    
    private var nextRequestID = 0

    private var pendingRequests: [
        Int: CheckedContinuation<UIImage, Error>
    ] = [:]

    private var requestWaiters: [
        Int: CheckedContinuation<Void, Never>
    ] = [:]

    private(set) var receivedStates: [PhotoEditState] = []

    func render(
        image: UIImage,
        state: PhotoEditState
    ) async throws -> UIImage {

        let requestID = nextRequestID

        nextRequestID += 1

        receivedStates.append(state)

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
        with image: UIImage
    ) {

        pendingRequests
            .removeValue(forKey: requestID)?
            .resume(returning: image)
    }

    func failRequest(_ requestID: Int) {

        pendingRequests
            .removeValue(forKey: requestID)?
            .resume(
                throwing: PhotoEditingError.renderingFailed
            )
    }
    
}
