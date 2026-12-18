//
//  PhotoTransform.swift
//  FrameEditor
//
//  Created by 이머영 on 12/18/26.
//

import Foundation

nonisolated struct PhotoTransform: Codable, Equatable, Sendable {
    
    private(set) var rotation: PhotoRotation
    
    private(set) var straightenAngle: Double
    
    private(set) var isFlippedHorizontally: Bool
    
    private(set) var isFlippedVertically: Bool
    
    private(set) var cropRect: PhotoCropRect
    
    static let straightenRange: ClosedRange<Double> = -45...45
    
    init(
        rotation: PhotoRotation = .zero,
        straightenAngle: Double = 0,
        isFlippedHorizontally: Bool = false,
        isFlippedVertically: Bool = false,
        cropRect: PhotoCropRect = .identity
    ) {
        
        self.rotation = rotation
        
        self.straightenAngle = Self.clampedAngle(
            straightenAngle
        )
        
        self.isFlippedHorizontally =
        isFlippedHorizontally
        
        self.isFlippedVertically =
        isFlippedVertically
        
        self.cropRect = cropRect
        
    }
    
    static let identity = PhotoTransform()
    
    var isIdentity: Bool {
        
        self == Self.identity
        
    }
    
    var totalRotationDegrees: Double {
        
        rotation.degrees + straightenAngle
        
    }
    
    var totalRotationRadians: Double {
        
        totalRotationDegrees * .pi / 180
        
    }
    
    var hasRotation: Bool {
        
        rotation != .zero || straightenAngle != 0
        
    }
    
    var hasFlip: Bool {
        
        isFlippedHorizontally || isFlippedVertically
        
    }
    
    var hasCrop: Bool {
        
        !cropRect.isIdentity
        
    }
    
    /// 하나의 축에만 반전이 적용되면
    /// 화면에서 보이는 회전 방향이 반대로 변경된다.
    /// 두 축 모두 반전된 경우에는 회전 방향이 유지된다.
    var isRotationDirectionReversed: Bool {
        
        isFlippedHorizontally != isFlippedVertically
        
    }
    
    /// 현재 반전 상태를 고려한 사용자 기준 회전 각도
    var displayRotationDegrees: Double {

        guard isRotationDirectionReversed else {
            return rotation.degrees
        }

        return (360 - rotation.degrees)
            .truncatingRemainder(dividingBy: 360)
        
    }

    /// 현재 반전 상태를 고려한 사용자 기준 미세 회전 각도
    var displayStraightenAngle: Double {

        isRotationDirectionReversed
            ? -straightenAngle
            : straightenAngle
        
    }
    
}

// MARK: - Transform Updates

extension PhotoTransform {

    /*mutating func rotateClockwise() {

        rotation = rotation.clockwise
        
    }*/

    /*mutating func rotateCounterClockwise() {

        rotation = rotation.counterClockwise
        
    }*/
    
    /// 화면에 표시된 이미지를 기준으로 시계 방향 회전
    mutating func rotateClockwise() {

        if isRotationDirectionReversed {
            rotation = rotation.counterClockwise
        } else {
            rotation = rotation.clockwise
        }
        
    }

    /// 화면에 표시된 이미지를 기준으로 반시계 방향 회전
    mutating func rotateCounterClockwise() {

        if isRotationDirectionReversed {
            rotation = rotation.clockwise
        } else {
            rotation = rotation.counterClockwise
        }
        
    }

    mutating func setStraightenAngle(_ angle: Double) {

        straightenAngle = Self.clampedAngle(angle)

    }
    
    /// 사용자 기준 미세 회전 각도를
    /// 내부 렌더링 각도로 변환하여 저장한다.
    mutating func setDisplayStraightenAngle(_ angle: Double) {

        let renderingAngle = isRotationDirectionReversed
            ? -angle
            : angle

        setStraightenAngle(renderingAngle)
        
    }

    mutating func toggleHorizontalFlip() {

        isFlippedHorizontally.toggle()

    }

    mutating func toggleVerticalFlip() {

        isFlippedVertically.toggle()

    }

    mutating func setCropRect(_ rect: PhotoCropRect) {

        cropRect = rect
    
    }
    
}

// MARK: - Reset

extension PhotoTransform {

    mutating func resetRotation() {

        rotation = .zero

        straightenAngle = 0
        
    }

    mutating func resetStraighten() {

        straightenAngle = 0
        
    }

    mutating func resetFlip() {

        isFlippedHorizontally = false

        isFlippedVertically = false
        
    }

    mutating func resetCrop() {

        cropRect = .identity
        
    }

    mutating func resetAll() {

        self = .identity
        
    }
    
}

// MARK: - Validation

private extension PhotoTransform {

    static func clampedAngle(_ angle: Double) -> Double {

        guard angle.isFinite else {

            return 0
            
        }

        return min(
            max(
                angle,
                straightenRange.lowerBound
            ),
            straightenRange.upperBound
        )
        
    }
    
}

// MARK: - Codable

extension PhotoTransform {

    private enum CodingKeys: String, CodingKey {

        case rotation
        case straightenAngle
        case isFlippedHorizontally
        case isFlippedVertically
        case cropRect
        
    }

    init(from decoder: Decoder) throws {

        let container = try decoder.container(
            keyedBy: CodingKeys.self
        )

        self.init(
            
            rotation: try container.decodeIfPresent(
                PhotoRotation.self,
                forKey: .rotation
            ) ?? .zero,

            straightenAngle: try container.decodeIfPresent(
                Double.self,
                forKey: .straightenAngle
            ) ?? 0,

            isFlippedHorizontally: try container.decodeIfPresent(
                Bool.self,
                forKey: .isFlippedHorizontally
            ) ?? false,

            isFlippedVertically: try container.decodeIfPresent(
                Bool.self,
                forKey: .isFlippedVertically
            ) ?? false,

            cropRect: try container.decodeIfPresent(
                PhotoCropRect.self,
                forKey: .cropRect
            ) ?? .identity
            
        )
        
    }
    
}
