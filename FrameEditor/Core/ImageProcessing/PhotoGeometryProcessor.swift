//
//  PhotoGeometryProcessor.swift
//  FrameEditor
//
//  Created by 이머영 on 12/19/26.
//

import Foundation
import CoreImage
import CoreGraphics

nonisolated enum PhotoGeometryProcessor {

    static func apply(
        to image: CIImage,
        transform: PhotoTransform
    ) throws -> CIImage {

        // 회전과 반전이 없다면 기존 이미지 반환
        guard transform.hasRotation
                || transform.hasFlip else {

            return image
        }

        try validateExtent(image.extent)

        // 회전 적용
        let rotatedImage = applyRotation(
            to: image,
            transform: transform
        )

        // 반전 적용
        let reflectedImage = applyReflection(
            to: rotatedImage,
            transform: transform
        )

        // 최종 이미지 좌표 보정
        return try normalizeExtent(
            of: reflectedImage
        )
        
    }
    
}

// MARK: - Rotation

private extension PhotoGeometryProcessor {

    static func applyRotation(
        to image: CIImage,
        transform: PhotoTransform
    ) -> CIImage {

        guard transform.hasRotation else {
            return image
        }

        // 1. 90도 단위 회전
        /// 정확한 회전 행렬을 사용하고 원점을 기준으로 회전한다.
        /// 홀수 크기의 이미지에서 중심점이 소수점 좌표가 되어
        /// 이미지 경계가 불필요하게 확장되는 문제를 방지한다.
        if transform.straightenAngle == 0 {

            let rotationTransform = makeQuarterTurnTransform(
                for: transform.rotation
            )

            return image.transformed(
                by: rotationTransform
            )
        }

        // 2. 미세 회전
        /// 사용자 기준 시계 방향 각도를
        /// Core Image 좌표계의 각도로 변환한다.
        let radians = -CGFloat(
            transform.totalRotationRadians
        )

        let rotationTransform = CGAffineTransform(
            rotationAngle: radians
        )

        let extent = image.extent

        // 미세 회전은 이미지 중심점을 기준으로 처리한다.
        let centeredTransform = makeCenteredTransform(
            rotationTransform,
            center: CGPoint(
                x: extent.midX,
                y: extent.midY
            )
        )

        return image.transformed(
            by: centeredTransform
        )
        
    }
    
}

// MARK: - Quarter Turn

private extension PhotoGeometryProcessor {

    static func makeQuarterTurnTransform(
        for rotation: PhotoRotation
    ) -> CGAffineTransform {

        switch rotation {

        case .zero:
            return .identity

        case .ninety:
            return CGAffineTransform(
                a: 0,
                b: -1,
                c: 1,
                d: 0,
                tx: 0,
                ty: 0
            )

        case .oneEighty:
            return CGAffineTransform(
                a: -1,
                b: 0,
                c: 0,
                d: -1,
                tx: 0,
                ty: 0
            )

        case .twoSeventy:
            return CGAffineTransform(
                a: 0,
                b: 1,
                c: -1,
                d: 0,
                tx: 0,
                ty: 0
            )
            
        }
        
    }
    
}

// MARK: - Centered Transform

private extension PhotoGeometryProcessor {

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

// MARK: - Reflection

private extension PhotoGeometryProcessor {

    static func applyReflection(
        to image: CIImage,
        transform: PhotoTransform
    ) -> CIImage {

        guard transform.hasFlip else {

            return image
        }

        let scaleX: CGFloat =
            transform.isFlippedHorizontally ? -1 : 1

        let scaleY: CGFloat =
            transform.isFlippedVertically ? -1 : 1

        let reflectionTransform = CGAffineTransform(
            scaleX: scaleX,
            y: scaleY
        )

        let centeredTransform = makeCenteredTransform(
            reflectionTransform,
            center: CGPoint(
                x: image.extent.midX,
                y: image.extent.midY
            )
        )

        return image.transformed(
            by: centeredTransform
        )
        
    }
    
}

// MARK: - Validation

private extension PhotoGeometryProcessor {

    static func validateExtent(
        _ extent: CGRect
    ) throws {

        guard !extent.isEmpty,
              !extent.isInfinite,
              !extent.isNull,
              extent.origin.x.isFinite,
              extent.origin.y.isFinite,
              extent.width.isFinite,
              extent.height.isFinite else {

            throw PhotoEditingError.invalidImageExtent
        }
        
    }
    
}

// MARK: - Extent Normalization

private extension PhotoGeometryProcessor {

    static func normalizeExtent(
        of image: CIImage
    ) throws -> CIImage {

        let extent = image.extent

        try validateExtent(extent)

        // 이미지의 실제 경계 원점을 (0, 0)으로 이동
        let translation = CGAffineTransform(
            translationX: -extent.minX,
            y: -extent.minY
        )

        let translatedImage = image.transformed(
            by: translation
        )

        // 정수 픽셀 크기로 보정
        let normalizedExtent = CGRect(
            x: 0,
            y: 0,
            width: ceil(extent.width),
            height: ceil(extent.height)
        )

        try validateExtent(normalizedExtent)

        return translatedImage.cropped(
            to: normalizedExtent
        )
        
    }
    
}
