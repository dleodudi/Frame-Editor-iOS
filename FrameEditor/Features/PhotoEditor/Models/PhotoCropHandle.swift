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

// MARK: - Resize Direction

extension PhotoCropHandle {
    
    /// 가로 방향으로 Crop 영역이 확장되는 방향
    var horizontalDirection: CGFloat {
        
        switch self {
            
        case .topLeft, .bottomLeft:
            return -1
            
        case .topRight, .bottomRight:
            return 1
            
        }
        
    }
    
    /// 세로 방향으로 Crop 영역이 확장되는 방향
    var verticalDirection: CGFloat {
        
        switch self {
            
        case .topLeft, .topRight:
            return -1
            
        case .bottomLeft, .bottomRight:
            return 1
            
        }
        
    }
    
    /// Resize 중 고정되어야 하는 반대편 모서리
    func oppositePosition(
        in rect: CGRect
    ) -> CGPoint {
        
        switch self {
            
        case .topLeft:
            return CGPoint(
                x: rect.maxX,
                y: rect.maxY
            )
            
        case .topRight:
            return CGPoint(
                x: rect.minX,
                y: rect.maxY
            )
            
        case .bottomLeft:
            return CGPoint(
                x: rect.maxX,
                y: rect.minY
            )
            
        case .bottomRight:
            return CGPoint(
                x: rect.minX,
                y: rect.minY
            )
            
        }
        
    }
    
}

// MARK: - Aspect Ratio Resizing

extension PhotoCropInteraction {
    
    /// 선택된 Aspect Ratio에 따라 Free Resize 또는 Fixed Resize를 수행한다
    static func resize(
        _ cropRect: PhotoCropRect,
        handle: PhotoCropHandle,
        translation: CGSize,
        in size: CGSize,
        aspectRatio: PhotoCropAspectRatio,
        minimumSize: CGFloat = 44
    ) -> PhotoCropRect {
        
        guard size.width.isFinite,
              size.height.isFinite,
              size.width > 0,
              size.height > 0
        else {
            return cropRect
        }
        
        /// Free 모드는 기존 Resize 로직을 재사용한다
        guard aspectRatio.isFixed else {
            return resize(
                cropRect,
                handle: handle,
                translation: translation,
                in: size,
                minimumSize: minimumSize
            )
        }
        
        /// 고정 비율 계산
        guard let ratio = aspectRatio.ratio(for: size),
              ratio.isFinite,
              ratio > 0
        else {
            return cropRect
        }
        
        return resizedFixed(
            cropRect,
            handle: handle,
            translation: translation,
            in: size,
            ratio: ratio,
            minimumSize: minimumSize
        )
        
    }
    
}

// MARK: - Fixed Ratio Resize

private extension PhotoCropInteraction {
    
    static func resizedFixed(
        _ cropRect: PhotoCropRect,
        handle: PhotoCropHandle,
        translation: CGSize,
        in size: CGSize,
        ratio: CGFloat,
        minimumSize: CGFloat
    ) -> PhotoCropRect {
        
        /// 1. 입력값 검증
        guard translation.width.isFinite,
              translation.height.isFinite,
              minimumSize.isFinite,
              minimumSize > 0,
              ratio.isFinite,
              ratio > 0 else {
            return cropRect
        }
        
        /// 2. 기존 Crop 영역의 화면 좌표
        let rect = screenRect(
            from: cropRect,
            in: size
        )
        
        guard rect.width > 0,
              rect.height > 0
        else {
            return cropRect
        }
        
        /// 고정 비율 Resize는 이미 선택한 비율에 맞게
        /// Crop 영역이 조정되어 있다는 것을 전제로 한다.
        let currentRatio = rect.width / rect.height
        
        guard abs(currentRatio - ratio) <= max(1, ratio) * 0.000001 else {
            return cropRect
        }
        
        /// 3. 반대편 모서리를 Anchor로 사용
        let anchor = handle.oppositePosition(
            in: rect
        )
        
        /// 4. 드래그 방향을 크기 변경 방향으로 변환
        let deltaWidth = translation.width * handle.horizontalDirection
        
        let deltaHeight = translation.height * handle.verticalDirection
        
        /// 5. 고정 비율을 유지하는 목표 크기 계산
        let proposedHeight = projectedHeight(
            currentSize: rect.size,
            deltaWidth: deltaWidth,
            deltaHeight: deltaHeight,
            ratio: ratio
        )
        
        /// 6. 이미지 내부에서 확장 가능한 최대 크기
        let maximumHeight = maximumFixedHeight(
            anchor: anchor,
            handle: handle,
            imageSize: size,
            ratio: ratio
        )
        
        guard maximumHeight.isFinite,
              maximumHeight > 0 else {
            return cropRect
        }
        
        /// 7. 최소 크기 계산
        let minimumHeight = minimumFixedHeight(
            currentSize: rect.size,
            ratio: ratio,
            minimumSize: minimumSize,
            maximumHeight: maximumHeight
        )
        
        /// 8. 최소 및 최대 크기 제한
        let height = clamp(
            proposedHeight,
            lower: minimumHeight,
            upper: maximumHeight
        )
        
        let width = height * ratio
        
        /// 9. Anchor 기준으로 새로운 Crop 영역 생성
        let resizedRect = makeFixedRect(
            anchor: anchor,
            handle: handle,
            width: width,
            height: height
        )
        
        /// 10. 정규화 좌표로 반환
        return normalizedRect(
            from: resizedRect,
            in: size
        )
        
    }
    
    /// 사용자의 드래그 입력을 고정 비율 방향으로 투영한다.
    static func projectedHeight(
        currentSize: CGSize,
        deltaWidth: CGFloat,
        deltaHeight: CGFloat,
        ratio: CGFloat
    ) -> CGFloat {

        let proposedWidth = currentSize.width + deltaWidth

        let proposedHeight = currentSize.height + deltaHeight

        /// 고정 비율 방향 벡터: (ratio, 1)
        ///
        /// 벡터 투영 공식:
        /// dot(v, d) / dot(d, d)
        ///
        /// v = (proposedWidth, proposedHeight)
        /// d = (ratio, 1)

        return (proposedWidth * ratio + proposedHeight) / (ratio * ratio + 1)
        
    }
    
    /// Anchor를 기준으로 고정 비율을 유지하면서
    /// 확장할 수 있는 최대 높이를 계산한다.
    static func maximumFixedHeight(
        anchor: CGPoint,
        handle: PhotoCropHandle,
        imageSize: CGSize,
        ratio: CGFloat
    ) -> CGFloat {

        let availableWidth: CGFloat

        let availableHeight: CGFloat

        /// 가로 방향으로 확장할 수 있는 거리
        if handle.horizontalDirection > 0 {

            availableWidth =
                imageSize.width - anchor.x

        } else {

            availableWidth = anchor.x
        }

        /// 세로 방향으로 확장할 수 있는 거리
        if handle.verticalDirection > 0 {

            availableHeight =
                imageSize.height - anchor.y

        } else {

            availableHeight = anchor.y
        }

        /// 가로 경계가 허용하는 최대 높이
        let heightFromWidth = availableWidth / ratio

        // 두 경계 중 먼저 도달하는 쪽을 선택한다.
        return max(
            0,
            min(heightFromWidth, availableHeight)
        )
        
    }
    
    /// 고정 비율을 유지하면서
    /// 최소 조작 크기를 만족하는 높이를 계산한다.
    static func minimumFixedHeight(
        currentSize: CGSize,
        ratio: CGFloat,
        minimumSize: CGFloat,
        maximumHeight: CGFloat
    ) -> CGFloat {

        /// 너비가 최소 크기를 만족하기 위해 필요한 높이
        let heightFromMinimumWidth = minimumSize / ratio

        /// 너비와 높이가 모두 최소 크기를 만족하도록 한다.
        let requiredHeight = max(
            minimumSize,
            heightFromMinimumWidth
        )

        /// 비율 변경 또는 화면 크기 변경으로
        /// 기존 영역이 이미 최소 크기보다 작은 경우를 고려한다.
        return min(
            requiredHeight,
            currentSize.height,
            maximumHeight
        )
        
    }
    
    /// 고정된 Anchor를 기준으로
    /// 새로운 Crop 영역을 생성한다.
    static func makeFixedRect(
        anchor: CGPoint,
        handle: PhotoCropHandle,
        width: CGFloat,
        height: CGFloat
    ) -> CGRect {

        let x: CGFloat

        let y: CGFloat

        if handle.horizontalDirection > 0 {

            x = anchor.x

        } else {

            x = anchor.x - width
        }

        if handle.verticalDirection > 0 {

            y = anchor.y

        } else {

            y = anchor.y - height
        }

        return CGRect(
            x: x,
            y: y,
            width: width,
            height: height
        )
        
    }
    
}
