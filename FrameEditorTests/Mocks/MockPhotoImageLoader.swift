//
//  MockPhotoImageLoader.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/8/26.
//

import Foundation
import UIKit
/// 일반적인 import와 달리 테스트를 위해 앱 모듈의 internal 접근 수준을 가진 타입과 멤버에도 접근할 수 있도록 해준다
/// 단, private 멤버까지 접근할 수 있는 것은 아니다
/// 따라서 ViewModel의 내부 상태를 테스트하기 위해 접근 제어자를 무조건 public으로 변경할 필요가 없다
@testable import FrameEditor

@MainActor
final class MockPhotoImageLoader: PhotoImageLoading {

    /// Result 타입: Swift에서 성공 또는 실패 결과를 표현하는 Enum
    var results: [Result<UIImage, Error>]

    var delay: Duration

    private(set) var loadCallCount = 0

    var onLoadStarted: (() -> Void)?

    init(
        results: [Result<UIImage, Error>],
        delay: Duration = .zero
    ) {
        self.results = results
        self.delay = delay
    }

    func loadImage(
        from source: any PhotoImageSource
    ) async throws -> UIImage {

        loadCallCount += 1

        onLoadStarted?()

        if delay > .zero {

            try await Task.sleep(for: delay)
        }

        try Task.checkCancellation()

        guard !results.isEmpty else {
            throw MockPhotoError.noConfiguredResult
        }

        return try results.removeFirst().get()
    }
    
}

// MARK: - Mock Source

struct MockPhotoSource: PhotoImageSource {

    func loadData() async throws -> Data? {
        nil
    }
    
}

// MARK: - Mock Error

enum MockPhotoError: LocalizedError {

    case loadingFailed

    case noConfiguredResult

    var errorDescription: String? {

        switch self {

        case .loadingFailed:
            return "Mock photo loading failed."

        case .noConfiguredResult:
            return "No mock result configured."
        }
    }
    
}
