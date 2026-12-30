//
//  PhotoCropGeometryCalculator.swift
//  FrameEditor
//
//  Created by 이머영 on 12/31/26.
//

import Foundation
import CoreGraphics

nonisolated enum PhotoCropGeometryCalculator {
    
    /// 회전 및 반전이 적용된 이미지의 Crop 이전 정규화 크기를 계산한다
    /// 이 메서드의 목적은 최종 편집 결과의 크기를 계산하는 것이 아니다
    /// Rotation과 Straighten이 적용됐지만 Crop은 적용되지 않은 이미지의 크기를 계산하는 것이 목적이다
    /// 나중에 기존 Crop 영역을 실제 픽셀 좌표로 변환하거나 새로운 정규화 좌표를 계산할 때 이 메서드를 사용할 것이다
    static func uncroppedImageSize(
        originalSize: CGSize,
        transform: PhotoTransform
    ) -> CGSize {
        
        guard isValidSize(originalSize) else {
            return .zero
        }
        
        /// 1. 90도 단위 회전
        /// 수학적으로 cos(90°)는 0이지만 컴퓨터에서는 정확하게 0이 아닐 수 있다
        /// 그래서 90도 단위 회전은 삼각함수를 사용하지 않고 직접 크기를 교환하는 방식으로 구현한다
        if transform.straightenAngle == 0 {
            
            return quarterTurnImageSize(
                originalSize: originalSize,
                rotation: transform.rotation
            )
        }
        
        /// 2. 원본 이미지 경계
        let originalExtent = CGRect(
            origin: .zero,
            size: originalSize
        )
        
        /// 3. 회전 행렬 생성
        let rotationTransform = makeRotationTransform(
            in: originalExtent,
            transform: transform
        )
        
        /// 4. 회전된 이미지의 경계 계산
        let rotatedExtent = originalExtent.applying(
            rotationTransform
        )
        
        /// 5. 정수 픽셀 경계로 확장
        let integralExtent = rotatedExtent.integral
        
        /// 6. 정규화된 이미지 크기 반환
        return normalizedImageSize(
            integralExtent.size
        )
        
    }
    
}

// MARK: - Quarter Turn

private extension PhotoCropGeometryCalculator {

    static func quarterTurnImageSize(
        originalSize: CGSize,
        rotation: PhotoRotation
    ) -> CGSize {

        switch rotation {

        case .zero, .oneEighty:

            return normalizedImageSize(originalSize)

        case .ninety, .twoSeventy:

            return normalizedImageSize(
                CGSize(
                    width: originalSize.height,
                    height: originalSize.width
                )
            )
            
        }
        
    }
    
}

// MARK: - Rotation Transform

private extension PhotoCropGeometryCalculator {

    static func makeRotationTransform(
        in extent: CGRect,
        transform: PhotoTransform
    ) -> CGAffineTransform {

        // Core Image 좌표계와 동일한 회전 방향
        let radians = -CGFloat(
            transform.totalRotationRadians
        )

        let rotationTransform = CGAffineTransform(
            rotationAngle: radians
        )

        let center = CGPoint(
            x: extent.midX,
            y: extent.midY
        )

        return makeCenteredTransform(
            rotationTransform,
            center: center
        )
        
    }

    static func makeCenteredTransform(
        _ transform: CGAffineTransform,
        center: CGPoint
    ) -> CGAffineTransform {

        let moveToOrigin = CGAffineTransform(
            translationX: -center.x,
            y: -center.y
        )

        let moveBack = CGAffineTransform(
            translationX: center.x,
            y: center.y
        )

        return moveToOrigin
            .concatenating(transform)
            .concatenating(moveBack)
    }
    
}

// MARK: - Normalization

private extension PhotoCropGeometryCalculator {

    static func normalizedImageSize(
        _ size: CGSize
    ) -> CGSize {

        guard isValidSize(size) else {

            return .zero
        }

        return CGSize(
            width: ceil(size.width),
            height: ceil(size.height)
        )
        
    }
    
}

// MARK: - Validation

private extension PhotoCropGeometryCalculator {

    static func isValidSize(
        _ size: CGSize
    ) -> Bool {

        size.width.isFinite
            && size.height.isFinite
            && size.width > 0
            && size.height > 0
        
    }
    
}
