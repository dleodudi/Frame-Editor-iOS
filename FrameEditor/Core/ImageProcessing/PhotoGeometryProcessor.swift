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

    /*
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
        
    }*/
    
    static func apply(to image: CIImage, transform: PhotoTransform) throws -> CIImage {
        
        // 회전, 반전, Crop이 모두 없다면 기존 이미지를 그대로 반환한다.
        guard transform.hasRotation
                || transform.hasFlip
                || transform.hasCrop
        else {
                return image
        }
        
        try validateExtent(image.extent)
        
        // 1. 회전 적용
        let rotatedImage = applyRotation(
            to: image,
            transform: transform
        )
        
        // 2. 반전 적용
        let reflectedImage = applyReflection(
            to: rotatedImage,
            transform: transform
        )
        
        // 3. 전체 반환 이미지의 좌표 정규화
        /// Crop 영역은 회전 및 반전이 완료됨
        /// 전체 이미지의 정규화 좌표를 기준으로 한다.
        let normalizedImage = try normalizeExtent(
            of: reflectedImage
        )
        
        // 4. Crop 적용
        let croppedImage = try applyCrop(
            to: normalizedImage,
            cropRect: transform.cropRect
        )
        
        // 5. Crop 결과 이미지의 좌표 정규화
        return try normalizeExtent(
            of: croppedImage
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

// MARK: - Crop

private extension PhotoGeometryProcessor {
    
    static func applyCrop(
        to image: CIImage,
        cropRect: PhotoCropRect
    ) throws -> CIImage {
        
        // 전체 이미지 영역이라면 불필요한 Crop 처리를 수행하지 않는다.
        guard !cropRect.isIdentity else {
            return image
        }
        
        let extent = image.extent
        
        try validateExtent(extent)
        
        // 정규화 좌표를 실제 픽셀 좌표로 변환
        let pixelRect = makeCropPixelRect(
            from: cropRect,
            in: extent
        )
        
        // 이미지 경계를 벗어나지 않도록 제한
        let boundedRect = pixelRect.intersection(
            extent
        )
        
        try validateExtent(boundedRect)
        
        // 실제 이미지 영역 추출
        return image.cropped(
            to: boundedRect
        )
        
    }
    
    /// 좌측 상단 기준 정규화 좌표를 Core Image의 실제 픽셀 좌표로 변환한다
    static func makeCropPixelRect(
        from cropRect: PhotoCropRect,
        in extent: CGRect
    ) -> CGRect {
        
        let x = CGFloat(cropRect.x)
        let y = CGFloat(cropRect.y)
        let width = CGFloat(cropRect.width)
        let height = CGFloat(cropRect.height)
        
        // 좌측 상단 기준 X 좌표 변환
        let minX = extent.minX + x * extent.width
        let maxX = extent.minX + (x + width) * extent.width
        
        // 좌측 상단 기준 Y 좌표를 Core Image의 좌측 하단 기준으로 변환
        let minY = extent.minY + (1 - y - height) * extent.height
        let maxY = extent.minY + (1 - y) * extent.height
        
        // 부동소수점 오차로 인해 정수 경계가 불필요하게 확장되는 현상을 방지
        let alignedMinX = floor(
            snapToPixelBoundary(minX)
        )
        
        let alignedMinY = floor(
            snapToPixelBoundary(minY)
        )
        
        let alignedMaxX = ceil(
            snapToPixelBoundary(maxX)
        )
        
        let alignedMaxY = ceil(
            snapToPixelBoundary(maxY)
        )
        
        // 매우 작은 Crop 영역도 최소 1픽셀을 확보한다
        return CGRect(
            x: alignedMinX,
            y: alignedMinY,
            width: max(1, alignedMaxX - alignedMinX),
            height: max(1, alignedMaxY - alignedMinY)
        )
        
    }
    
    /// 정수 픽셀 경계에 매우 가까운 좌표를 해당 정수 좌표로 보정한다
    /// ex) 300.00000000000006 -> 300
    ///    299.99999999999994 -> 300
    static func snapToPixelBoundary(
        _ value: CGFloat
    ) -> CGFloat {
        
        let nearestPixel = value.rounded()
        
        let tolerance: CGFloat = 0.0000001
        
        guard abs(value - nearestPixel) <= tolerance else {
            return value
        }
        
        return nearestPixel
        
    }
    
}
