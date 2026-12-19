//
//  PhotoCropHandle.swift
//  FrameEditor
//
//  Created by 이머영 on 12/19/26.
//

import Foundation
import CoreGraphics

/// Crop 영역에서 크기를 조절할 수 있는 모서리
nonisolated enum PhotoCropHandle: CaseIterable, Hashable, Sendable {
    
    case topLeft
    case topRight
    case bottomLeft
    case bottomRight
    
}

extension PhotoCropHandle {
    
    /// 현재 Crop 영역을 기준으로 각 모서리의 화면 좌표를 반환한다
    func position(in rect: CGRect) -> CGPoint {
        
        switch self {
            
        case .topLeft:
            return CGPoint(
                x: rect.minX,
                y: rect.minY
            )
            
        case .topRight:
            return CGPoint(
                x: rect.maxX,
                y: rect.minY
            )
            
        case .bottomLeft:
            return CGPoint(
                x: rect.minX,
                y: rect.maxY
            )
            
        case .bottomRight:
            return CGPoint(
                x: rect.maxX,
                y: rect.maxY
            )
            
        }
        
    }
    
}

/// Crop 영역의 이동 및 크기 조절을 담당한다
///
/// SwiftUI View에 의존하지 않는 순수 좌표 계산 로직으로 Gesture 동작을 독립적으로 테스트할 수 있다
nonisolated enum PhotoCropInteraction {
    
    /// 정규화 좌표를 화면 좌표로 변환한다
    static func screenRect(
        from cropRect: PhotoCropRect,
        in size: CGSize
    ) -> CGRect {
        
        CGRect(
            x: CGFloat(cropRect.x) * size.width,
            y: CGFloat(cropRect.y) * size.height,
            width: CGFloat(cropRect.width) * size.width,
            height: CGFloat(cropRect.height) * size.height
        )
        
    }
    
    /// 화면 좌표를 정규화 좌표로 변환한다
    static func normalizedRect(
        from rect: CGRect,
        in size: CGSize
    ) -> PhotoCropRect {
        
        guard size.width > 0,
              size.height > 0
        else {
            return .identity
        }
        
        return PhotoCropRect(
            x: Double(rect.minX / size.width),
            y: Double(rect.minY / size.height),
            width: Double(rect.width / size.width),
            height: Double(rect.height / size.height)
        )
        
    }
    
}

// MARK: - Movement

extension PhotoCropInteraction {
    
    /// 이동할 때는 Crop 영역의 너비와 높이를 유지하고 X, Y 좌표만 변경한다
    /// ex) 이미지 오른쪽 끝까지 이동하면 더 이상 오른쪽으로 움직이지 않도록 제한하는 구조다
    static func move(
        _ cropRect: PhotoCropRect,
        translation: CGSize,
        in size: CGSize
    ) -> PhotoCropRect {
        
        guard size.width > 0,
              size.height > 0,
              size.width.isFinite,
              size.height.isFinite,
              translation.width.isFinite,
              translation.height.isFinite
        else {
            return cropRect
        }
        
        let rect = screenRect(
            from: cropRect,
            in: size
        )
        
        // 이동 가능한 최대 좌표
        let maxX = max(
            0,
            size.width - rect.width
        )
        
        let maxY = max(
            0,
            size.height - rect.height
        )
        
        // 이미지 경계를 벗어나지 않도록 제한한다
        let newX = clamp(
            rect.minX + translation.width,
            lower: 0,
            upper: maxX
        )
        
        let newY = clamp(
            rect.minY + translation.height,
            lower: 0,
            upper: maxY
        )
        
        let movedRect = CGRect(
            x: newX,
            y: newY,
            width: rect.width,
            height: rect.height
        )
        
        return normalizedRect(
            from: movedRect,
            in: size
        )
        
    }
    
}

// MARK: - Resizing

extension PhotoCropInteraction {

    static func resize(
        _ cropRect: PhotoCropRect,
        handle: PhotoCropHandle,
        translation: CGSize,
        in size: CGSize,
        minimumSize: CGFloat = 44
    ) -> PhotoCropRect {

        guard size.width > 0,
              size.height > 0,
              size.width.isFinite,
              size.height.isFinite,
              translation.width.isFinite,
              translation.height.isFinite,
              minimumSize.isFinite,
              minimumSize > 0 else {
            return cropRect
        }

        let rect = screenRect(
            from: cropRect,
            in: size
        )

        // 현재 영역이 이미 최소 크기보다 작은 경우에도
        // 반대편 모서리가 강제로 이동하지 않도록 제한한다.
        let minWidth = min(
            minimumSize,
            rect.width
        )

        let minHeight = min(
            minimumSize,
            rect.height
        )

        var minX = rect.minX
        var minY = rect.minY
        var maxX = rect.maxX
        var maxY = rect.maxY

        switch handle {

        case .topLeft:

            minX = clamp(
                rect.minX + translation.width,
                lower: 0,
                upper: maxX - minWidth
            )

            minY = clamp(
                rect.minY + translation.height,
                lower: 0,
                upper: maxY - minHeight
            )

        case .topRight:

            maxX = clamp(
                rect.maxX + translation.width,
                lower: minX + minWidth,
                upper: size.width
            )

            minY = clamp(
                rect.minY + translation.height,
                lower: 0,
                upper: maxY - minHeight
            )

        case .bottomLeft:

            minX = clamp(
                rect.minX + translation.width,
                lower: 0,
                upper: maxX - minWidth
            )

            maxY = clamp(
                rect.maxY + translation.height,
                lower: minY + minHeight,
                upper: size.height
            )

        case .bottomRight:

            maxX = clamp(
                rect.maxX + translation.width,
                lower: minX + minWidth,
                upper: size.width
            )

            maxY = clamp(
                rect.maxY + translation.height,
                lower: minY + minHeight,
                upper: size.height
            )
            
        }

        let resizedRect = CGRect(
            x: minX,
            y: minY,
            width: maxX - minX,
            height: maxY - minY
        )

        return normalizedRect(
            from: resizedRect,
            in: size
        )
        
    }
    
}

// MARK: - Helpers

/// Resize 동작 원리
///     조절 Handle       이동하는 경계         고정되는 모서리
///     Top Left             minX, minY         Bottom Right
///     Top Right           maxX, minY        Bottom Left
///     Bottom Left       minX, maxY        Top Right
///     Bottom Right     maxX, maxY       Top Left
/// 이 구조에서는 사용자가 한쪽 모서리를 움직여도 반대쪽 모서리는 고정된다
/// 또한 최소 크기와 이미지 경계를 제한하기 때문에 Crop 영역이 뒤집히거나 이미지 밖으로 나가는 것을 방지할 수 있다
private extension PhotoCropInteraction {

    static func clamp(
        _ value: CGFloat,
        lower: CGFloat,
        upper: CGFloat
    ) -> CGFloat {

        min(
            max(value, lower),
            max(lower, upper)
        )
        
    }
    
}
