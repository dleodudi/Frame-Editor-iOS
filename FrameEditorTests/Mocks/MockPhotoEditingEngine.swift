//
//  MockPhotoEditingEngine.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/12/26.
//

import Foundation
import UIKit

@testable import FrameEditor

actor MockPhotoEditingEngine: PhotoEditing {
    
    private let resultImage: UIImage
    
    private let delay: Duration
    
    private let shouldFail: Bool
    
    private(set) var renderCallCount = 0
    
    private(set) var receivedImages: [UIImage] = []
    
    /// 기존 Mock에서는 Adjustment를 직접 저장했찌만 이제 전체 편집 상태를 전달받기 때문에 receivedStates만 저장하면 된다
    private(set) var receivedStates: [PhotoEditState] = []
    
    var receivedAdjustments: [PhotoAdjustment] {
        
        /// 기존 테스트와의 호환성을 위해 다음 Computed Property를 제공하는 것이다
        /// 이렇게 하면 동일한 정보를 두 개의 배열에 중복 저장하지 않아도 된다
        /// 기존 ViewModel 테스트에서 사용하는 코드도 유지할 수 있다
        receivedStates.map { $0.adjustment }
        
    }
    
    init(
        resultImage: UIImage,
        delay: Duration = .zero,
        shouldFail: Bool = false
    ) {
        
        self.resultImage = resultImage
        
        self.delay = delay
        
        self.shouldFail = shouldFail
        
    }
    
    func render(
        image: UIImage,
        state: PhotoEditState
    ) async throws -> UIImage {
        
        renderCallCount += 1
        
        receivedImages.append(image)
        
        receivedStates.append(state)
        
        if delay > .zero {
            
            try await Task.sleep(
                for: delay
            )
            
        }
        
        try Task.checkCancellation()
        
        if shouldFail {
            
            throw PhotoEditingError.renderingFailed
            
        }
        
        return resultImage
        
    }
    
    
    
}
