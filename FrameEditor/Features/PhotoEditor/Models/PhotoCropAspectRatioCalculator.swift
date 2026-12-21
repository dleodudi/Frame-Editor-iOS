//
//  PhotoCropAspectRatioCalculator.swift
//  FrameEditor
//
//  Created by 이머영 on 12/21/26.
//

import Foundation
import CoreGraphics

/// Crop 영역에 고정 종횡비를 적용하는 순수 좌표 계산 로직
nonisolated enum PhotoCropAspectRatioCalculator {
    
    /// 기존 Crop 영역 내부에서 지정된 비율을 만족하는 가장 큰 Crop 영역을 계산한다
    static func apply(
        _ aspectRatio: PhotoCropAspectRatio,
        to cropRect: PhotoCropRect,
        in imageSize: CGSize
    ) -> PhotoCropRect {
        
        /// 유효하지 않은 이미지 크기라면 기존 Crop 상태를 유지한다
        guard isValidSize(imageSize) else {
            return cropRect
        }
        
        /// Free 모드에서는 기존 Crop 영역을 유지한다
        guard let ratio = aspectRatio.ratio(
            for: imageSize
        ) else {
            return cropRect
        }
        
        guard ratio.isFinite,
              ratio > 0
        else {
            return cropRect
        }
        
        /// 정규화 좌표를 실제 이미지 영역 좌표로 변환한다
        let currentRect = PhotoCropInteraction.screenRect(from: cropRect, in: imageSize)
        
        guard isValidSize(currentRect.size) else {
            return cropRect
        }
        
        /// 현재 영역 내부에 들어가는 최대 크기를 계산한다
        let fittedSize = fitSize(
            aspectRatio: ratio,
            inside: currentRect.size
        )
        
        guard isValidSize(fittedSize) else {
            return cropRect
        }
        
        /// 기존 Crop 영역의 중심점을 유지한다
        let fittedRect = CGRect(
            x: currentRect.midX - fittedSize.width / 2,
            y: currentRect.midY - fittedSize.height / 2,
            width: fittedSize.width,
            height: fittedSize.height
        )
        
        /// 부동소수점 계산 오차를 교려하여 이미지 영역 내부로 위치를 제한한다
        let boundedRect = constrain(
            fittedRect,
            in: imageSize
        )
        
        /// 다시 정규화 좌표로 변환한다
        return PhotoCropInteraction.normalizedRect(from: boundedRect, in: imageSize)
        
    }
    
}

// MARK: - Size Circulation

/// [동작원리]
/// case 1. 400 x 300 영역에서 Square 선택
///     현재 비율 400 / 300 = 1.333
///     목표 비율 : 1.0
///     : 현재 비율 > 목표 비율
///     - 높이를 유지하고 넓이를 줄인다
///     Width = 300 x 1 = 300
///     Height = 300
///     : 결과 300 x 300
/// case 2. 400 x 300 영역에서 16:9 선택
///     현재 비율 : 1.333
///     목표 비율 : 1.777
///     : 현재 비율 < 목표 비율
///     - 너비를 유지하고 높이를 줄인다
///     Width = 400
///     Height = 400 / 1.777 = 225
///     : 결과 400 x 225

private extension PhotoCropAspectRatioCalculator {
    
    /// 주어진 영역 내부에 들어가는 최대 크기의 고정 비율 영역을 계산한다
    static func fitSize(
        aspectRatio: CGFloat,
        inside size: CGSize
    ) -> CGSize {
        
        let currentRatio = size.width / size.height
        
        if currentRatio > aspectRatio {
            
            /// 현재 영역이 목표 비율보다 가로로 넓다
            /// 높이는 유지하고 너비를 줄인다
            return CGSize(
                width: size.height * aspectRatio,
                height: size.height
            )
            
        } else {
            
            /// 현재 영역이 목표 비율보다 세로로 길다
            /// 너비는 유지하고 높이는 줄인다
            return CGSize(
                width: size.width,
                height: size.height / aspectRatio
            )
            
        }
        
    }
    
}

// MARK: - Bounds

private extension PhotoCropAspectRatioCalculator {
    
    /// Crop 영역의 크기를 유지하면서 이미지 경계 내부로 위치를 제한한다
    static func constrain(
        _ rect: CGRect,
        in imageSize: CGSize
    ) -> CGRect {
        
        let maxX = max(
            0,
            imageSize.width - rect.width
        )
        
        let maxY = max(
            0,
            imageSize.height - rect.height
        )
        
        let x = min(
            max(rect.minX, 0),
            maxX
        )
        
        let y = min(
            max(rect.minY, 0),
            maxY
        )
        
        return CGRect(
            x: x,
            y: y,
            width: rect.width,
            height: rect.height
        )
        
    }
    
}

// MARK: - Validation

private extension PhotoCropAspectRatioCalculator {
    
    static func isValidSize(
        _ size: CGSize
    ) -> Bool {
        
        size.width.isFinite
            && size.height.isFinite
            && size.width > 0
            && size.height > 0
        
    }
    
}
