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
    
    private(set) var receivedAdjustments: [PhotoAdjustment] = []
    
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
        adjustment: PhotoAdjustment
    ) async throws -> UIImage {
        
        renderCallCount += 1
        
        receivedImages.append(image)
        
        receivedAdjustments.append(adjustment)
        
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
