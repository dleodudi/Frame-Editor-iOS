//
//  PhotoThumbnailGenerating.swift
//  FrameEditor
//
//  Created by 이머영 on 12/15/26.
//

import Foundation
import SwiftUI

/// 기존 이미지 처리 엔진과 동일하게 ViewModel이 구제척인 구현체에 의존하지 않도록 하기위해 Protocol로 구현
/// 실제 앱에서는 PhotoTumbnailEngine을 사용하고, 테스트에서는 MockPhotoEditingEngine 사용 가능
nonisolated protocol PhotoThumbnailGenerating: Sendable {
    
    func generateThumbnails(
        from image: UIImage,
        maxPixelSize: Int
    ) async throws -> [PhotoFilter: UIImage]
    
}
