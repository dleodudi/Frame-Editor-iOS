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

struct PhotoImageLoader: PhotoImageLoading {
    
    func loadImage(
        from source: any PhotoImageSource
    ) async throws -> UIImage {
        
        // 1. 작업 시작 전 취소 여부 확인
        try Task.checkCancellation()
        
        // 2. 이미지 데이터 로딩
        guard let data = try await source.loadData() else {
            throw PhotoImageLoadingError.dataUnavailable
        }
        
        // 3. 작업 취소 여부 확인
        try Task.checkCancellation()
        
        // 4. UIImage 생성
        guard let image = UIImage(data: data) else {
            throw PhotoImageLoadingError.invalidImageData
        }
        
        // 5. 작업 취소 여부 재확인
        try Task.checkCancellation()
        
        // 6. 이미지 정보 출력
        #if DEBUG
        Self.logImageInformation(
            image: image,
            dataSize: data.count
        )
        #endif
        
        // 7. 이미지 반환
        return image
    }
    
}

// MARK: - Debug

#if DEBUG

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
        
        /// Image Orientation
        /// 아이폰을 세로로 들고 사진을 찍었다고 해서 이미지 파일 내부의 픽셀 데이터도 반드시 세로 방향으로 저장되는 것은 아니다
        /// 이미지의 방향을 나타내는 메타데이터를 함께 저장할 수 있다
        /// [image.imageOrientation]
        ///     .up: 기본 방향
        ///     .down: 180도 회전된 방향
        ///     .left: 왼쪽 방향
        ///     .right: 오른쪽 방향
        ///     .upMirrored: 기본 방향 반전
        ///     .downMirrored: 180도 방향 반전
        ///     .leftMirrored: 왼쪽 방향 반전
        ///     .rightMirrored: 오른쪽 방향 반전
        /// Image(uiImage: image) 방식은 방향 정보를 반영해서 표시해주지만 CGImage는 별로도 적용되지 않기 떄문에 별도로 관리가 필요하다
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

#endif
