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
    
}

// MARK: - Transform Updates

extension PhotoTransform {

    mutating func rotateClockwise() {

        rotation = rotation.clockwise
        
    }

    mutating func rotateCounterClockwise() {

        rotation = rotation.counterClockwise
        
    }

    mutating func setStraightenAngle(_ angle: Double) {

        straightenAngle = Self.clampedAngle(angle)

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
