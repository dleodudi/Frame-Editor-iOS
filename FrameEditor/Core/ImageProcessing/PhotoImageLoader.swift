//
//  PhotoImageLoader.swift
//  FrameEditor
//
//  Created by 이머영 on 12/6/26.
//

import Foundation
import SwiftUI
import PhotosUI
import UIKit

enum PhotoImageLoader {
    
    static func loadImage(
        from item: PhotosPickerItem
    ) async throws -> UIImage {
        
        // 1. 이미지 데이터 로딩
        guard let data = try await item.loadTransferable(
            type: Data.self
        ) else {
            throw PhotoImageLoadingError.dataUnavailable
        }
        
        // 2. 작업 취소 여부 확인
        try Task.checkCancellation()
        
        // 3. UIImage 생성
        guard let image = UIImage(data: data) else {
            throw PhotoImageLoadingError.invalidImageData
        }
        
        // 4. 작업 취소 여부 재확인
        try Task.checkCancellation()
        
        // 5. 디버그 정보 출력
        #if DEBUG
        logImageInformation(
            image: image,
            dataSize: data.count
        )
        #endif
        
        // 6. 이미지 반환
        return image
    }
    
}

// MARK: - Debug

private extension PhotoImageLoader {
    
    static func logImageInformation(
        image: UIImage,
        dataSize: Int
    ) {
        
        let width = Int(
            image.size.width * image.scale
        )
        
        let height = Int(
            image.size.height * image.scale
        )
        
        let fileSize = Double(dataSize) / 1_048_576
        
        let estimatedMemory =
            Double(width) * Double(height) * 4
            / 1_048_576
        
        print("""
            ===== Photo Image Loaded =====
            Resolution: \(width) x \(height)
            Scale: \(image.scale)
            Data Size: \(String(format: "%.2f", fileSize)) MiB
            Estimated Bitmap Size: \(String(format: "%.2f", estimatedMemory)) MiB
            Orientation: \(image.imageOrientation.rawValue)
            ==============================
            """)
        
    }
    
}
