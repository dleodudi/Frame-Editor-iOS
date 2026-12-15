//
//  PhotoThumbnailGenerating.swift
//  FrameEditor
//
//  Created by 이머영 on 12/15/26.
//

import Foundation

nonisolated protocol PhotoThumbnailGenerating: Sendable {
    
    func generateThumbnails(
        from image: UIImage,
        maxPixelSize: Int
    ) async throws -> [PhotoFilter: UIImage]
    
}
