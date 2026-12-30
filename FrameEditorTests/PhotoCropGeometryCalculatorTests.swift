//
//  PhotoCropGeometryCalculatorTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/31/26.
//

import Foundation
import CoreGraphics
import Testing
import CoreImage

@testable import FrameEditor

@Suite("Photo Crop Geometry Calculator Tests")
struct PhotoCropGeometryCalculatorTests {

    private let originalSize = CGSize(
        width: 1668,
        height: 2500
    )

    // MARK: - Identity

    @Test("Identity transform preserves original size")
    func identityTransform() {

        let result = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: originalSize,
                transform: .identity
            )

        #expect(result == originalSize)
    }

    // MARK: - Quarter Turn

    @Test(
        "Quarter turn calculates exact image dimensions",
        arguments: PhotoRotation.allCases
    )
    func quarterTurnDimensions(
        rotation: PhotoRotation
    ) {

        let transform = PhotoTransform(
            rotation: rotation
        )

        let result = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: originalSize,
                transform: transform
            )

        switch rotation {

        case .zero, .oneEighty:

            #expect(result == originalSize)

        case .ninety, .twoSeventy:

            #expect(
                result == CGSize(
                    width: 2500,
                    height: 1668
                )
            )
        }
    }

    @Test(
        "Quarter turn supports odd image dimensions",
        arguments: PhotoRotation.allCases
    )
    func oddImageDimensions(
        rotation: PhotoRotation
    ) {

        let size = CGSize(
            width: 120,
            height: 91
        )

        let transform = PhotoTransform(
            rotation: rotation
        )

        let result = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: size,
                transform: transform
            )

        switch rotation {

        case .zero, .oneEighty:

            #expect(
                result == CGSize(
                    width: 120,
                    height: 91
                )
            )

        case .ninety, .twoSeventy:

            #expect(
                result == CGSize(
                    width: 91,
                    height: 120
                )
            )
        }
    }

    // MARK: - Straighten

    @Test(
        "Straighten calculates expanded square bounds",
        arguments: [-45.0, 45.0]
    )
    func straightenSquareImage(
        angle: Double
    ) {

        let size = CGSize(
            width: 100,
            height: 100
        )

        let transform = PhotoTransform(
            straightenAngle: angle
        )

        let result = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: size,
                transform: transform
            )

        #expect(
            result == CGSize(
                width: 142,
                height: 142
            )
        )
    }

    @Test("Straighten calculates rectangular bounds")
    func straightenRectangularImage() {

        let size = CGSize(
            width: 200,
            height: 100
        )

        let transform = PhotoTransform(
            straightenAngle: 30
        )

        let result = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: size,
                transform: transform
            )

        #expect(
            result == CGSize(
                width: 224,
                height: 188
            )
        )
    }

    @Test(
        "Positive and negative straighten produce equal bounds",
        arguments: [0.5, 10.0, 20.0, 30.0, 45.0]
    )
    func symmetricStraightenBounds(
        angle: Double
    ) {

        let positiveTransform = PhotoTransform(
            straightenAngle: angle
        )

        let negativeTransform = PhotoTransform(
            straightenAngle: -angle
        )

        let positiveSize = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: originalSize,
                transform: positiveTransform
            )

        let negativeSize = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: originalSize,
                transform: negativeTransform
            )

        #expect(positiveSize == negativeSize)
    }

    // MARK: - Combined Rotation

    @Test("Quarter turn and straighten swap expanded dimensions")
    func combinedRotationAndStraighten() {

        let straightenTransform = PhotoTransform(
            straightenAngle: 20
        )

        let combinedTransform = PhotoTransform(
            rotation: .ninety,
            straightenAngle: 20
        )

        let straightenSize = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: originalSize,
                transform: straightenTransform
            )

        let combinedSize = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: originalSize,
                transform: combinedTransform
            )

        #expect(
            combinedSize.width == straightenSize.height
        )

        #expect(
            combinedSize.height == straightenSize.width
        )
    }

    // MARK: - Reflection

    @Test(
        "Reflection does not affect image dimensions",
        arguments: [false, true],
        [false, true]
    )
    func reflectionDoesNotAffectSize(
        horizontalFlip: Bool,
        verticalFlip: Bool
    ) {

        let baseline = PhotoTransform(
            rotation: .ninety,
            straightenAngle: 15
        )

        let reflected = PhotoTransform(
            rotation: .ninety,
            straightenAngle: 15,
            isFlippedHorizontally: horizontalFlip,
            isFlippedVertically: verticalFlip
        )

        let baselineSize = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: originalSize,
                transform: baseline
            )

        let reflectedSize = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: originalSize,
                transform: reflected
            )

        #expect(baselineSize == reflectedSize)
    }

    // MARK: - Crop

    @Test("Crop does not affect uncropped image dimensions")
    func cropDoesNotAffectSize() {

        let baseline = PhotoTransform(
            rotation: .ninety,
            straightenAngle: 15
        )

        let cropped = PhotoTransform(
            rotation: .ninety,
            straightenAngle: 15,
            cropRect: PhotoCropRect(
                x: 0.2,
                y: 0.2,
                width: 0.5,
                height: 0.5
            )
        )

        let baselineSize = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: originalSize,
                transform: baseline
            )

        let croppedSize = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: originalSize,
                transform: cropped
            )

        #expect(baselineSize == croppedSize)
    }

    // MARK: - Validation

    @Test(
        "Invalid original size returns zero",
        arguments: [
            CGSize.zero,
            CGSize(width: 0, height: 100),
            CGSize(width: 100, height: 0),
            CGSize(width: -100, height: 100),
            CGSize(width: 100, height: -100),
            CGSize(width: CGFloat.infinity, height: 100),
            CGSize(width: 100, height: CGFloat.infinity),
            CGSize(width: CGFloat.nan, height: 100),
            CGSize(width: 100, height: CGFloat.nan)
        ]
    )
    func invalidOriginalSize(
        size: CGSize
    ) {

        let result = PhotoCropGeometryCalculator
            .uncroppedImageSize(
                originalSize: size,
                transform: .identity
            )

        #expect(result == .zero)
    }
    
    // MARK: - Geometry Processor Integration

    @Test(
        "Calculated bounds match geometry processor extent",
        arguments: PhotoRotation.allCases,
        [-45.0, -15.0, -0.5, 0.0, 0.5, 15.0, 45.0]
    )
    func matchesGeometryProcessorExtent(
        rotation: PhotoRotation,
        angle: Double
    ) throws {

        let sizes: [CGSize] = [
            CGSize(width: 120, height: 91),
            CGSize(width: 1668, height: 2500),
            CGSize(width: 400, height: 400)
        ]

        for size in sizes {

            let image = CIImage(
                color: CIColor(
                    red: 1,
                    green: 0,
                    blue: 0
                )
            )
            .cropped(
                to: CGRect(
                    origin: .zero,
                    size: size
                )
            )

            let transform = PhotoTransform(
                rotation: rotation,
                straightenAngle: angle
            )

            let calculatedSize = PhotoCropGeometryCalculator
                .uncroppedImageSize(
                    originalSize: size,
                    transform: transform
                )

            let processedImage = try PhotoGeometryProcessor.apply(
                to: image,
                transform: transform
            )

            #expect(
                calculatedSize == processedImage.extent.size,
                """
                Original: \(size)
                Rotation: \(rotation.degrees)
                Straighten: \(angle)
                Calculated: \(calculatedSize)
                Actual: \(processedImage.extent.size)
                """
            )

            #expect(processedImage.extent.origin == .zero)
        }
    }
    
    // MARK: - Integral Extent Investigation

    @Test("Investigate Core Image integral extent")
    func investigateIntegralExtent() throws {

        let size = CGSize(
            width: 120,
            height: 91
        )

        let originalExtent = CGRect(
            origin: .zero,
            size: size
        )

        let image = CIImage(
            color: CIColor(
                red: 1,
                green: 0,
                blue: 0
            )
        )
        .cropped(to: originalExtent)

        let transform = PhotoTransform(
            straightenAngle: -0.5
        )

        let radians = -CGFloat(
            transform.totalRotationRadians
        )

        let center = CGPoint(
            x: originalExtent.midX,
            y: originalExtent.midY
        )

        // Geometry Processor와 동일한 회전 행렬 생성
        let rotationTransform = CGAffineTransform(
            translationX: -center.x,
            y: -center.y
        )
        .concatenating(
            CGAffineTransform(
                rotationAngle: radians
            )
        )
        .concatenating(
            CGAffineTransform(
                translationX: center.x,
                y: center.y
            )
        )

        // Core Graphics의 수학적 경계
        let mathematicalExtent = originalExtent.applying(
            rotationTransform
        )

        // 정수 픽셀 경계
        let integralExtent = mathematicalExtent.integral

        // 실제 Core Image 회전 경계
        let rotatedImage = image.transformed(
            by: rotationTransform
        )

        let actualExtent = rotatedImage.extent

        #expect(
            integralExtent == actualExtent,
            "Mathematical: \(mathematicalExtent), Integral: \(integralExtent), Actual: \(actualExtent)"
        )
    }
    
}
