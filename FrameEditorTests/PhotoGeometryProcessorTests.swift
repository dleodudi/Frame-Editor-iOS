//
//  PhotoGeometryProcessorTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/19/26.
//

import Foundation
import CoreImage
import Testing

@testable import FrameEditor

@Suite("PhotoGeometryProcessor Tests")
struct PhotoGeometryProcessorTests {

    private func makeImage(
        width: CGFloat = 120,
        height: CGFloat = 90,
        origin: CGPoint = .zero
    ) -> CIImage {

        CIImage(
            color: CIColor(
                red: 1,
                green: 0,
                blue: 0
            )
        )
        .cropped(
            to: CGRect(
                x: origin.x,
                y: origin.y,
                width: width,
                height: height
            )
        )
    }

    @Test("Identity transform preserves image extent")
    func identityTransform() throws {

        let image = makeImage()

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: .identity
        )

        #expect(result.extent == image.extent)
    }

    @Test(
        "Quarter-turn rotations preserve correct dimensions",
        arguments: PhotoRotation.allCases
    )
    func quarterTurnDimensions(
        rotation: PhotoRotation
    ) throws {

        let image = makeImage()

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                rotation: rotation
            )
        )

        let swapsDimensions =
            rotation == .ninety
            || rotation == .twoSeventy

        #expect(
            result.extent.width
            == (swapsDimensions ? 90 : 120)
        )

        #expect(
            result.extent.height
            == (swapsDimensions ? 120 : 90)
        )

        #expect(result.extent.origin == .zero)
    }

    @Test("Quarter turn supports odd image dimensions")
    func oddDimensions() throws {

        let image = makeImage(
            width: 120,
            height: 91
        )

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                rotation: .ninety
            )
        )

        #expect(result.extent.width == 91)
        #expect(result.extent.height == 120)
        #expect(result.extent.origin == .zero)
    }

    @Test("Rotation normalizes non-zero image origin")
    func normalizesOrigin() throws {

        let image = makeImage(
            origin: CGPoint(
                x: -50,
                y: 100
            )
        )

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                rotation: .ninety
            )
        )

        #expect(result.extent.origin == .zero)
        #expect(result.extent.width == 90)
        #expect(result.extent.height == 120)
    }

    @Test("Horizontal flip preserves image dimensions")
    func horizontalFlip() throws {

        let image = makeImage()

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                isFlippedHorizontally: true
            )
        )

        #expect(result.extent == image.extent)
    }

    @Test("Vertical flip preserves image dimensions")
    func verticalFlip() throws {

        let image = makeImage()

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                isFlippedVertically: true
            )
        )

        #expect(result.extent == image.extent)
    }

    @Test("Straighten expands image bounding box")
    func straightenBoundingBox() throws {

        let image = makeImage(
            width: 100,
            height: 100
        )

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                straightenAngle: 45
            )
        )

        // 100 * sqrt(2) = 약 141.42
        // ceil 적용 후 142
        #expect(result.extent.width == 142)
        #expect(result.extent.height == 142)
        #expect(result.extent.origin == .zero)
    }

    @Test("Infinite image extent is rejected")
    func invalidExtent() {

        let image = CIImage(
            color: CIColor(
                red: 1,
                green: 0,
                blue: 0
            )
        )

        #expect(throws: PhotoEditingError.self) {

            try PhotoGeometryProcessor.apply(
                to: image,
                transform: PhotoTransform(
                    rotation: .ninety
                )
            )
        }
    }
    
    @Test("Crop extracts the selected image region")
    func cropImageRegion() throws {

        let image = makeImage(
            width: 120,
            height: 80
        )

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                cropRect: PhotoCropRect(
                    x: 0.25,
                    y: 0.25,
                    width: 0.5,
                    height: 0.5
                )
            )
        )

        #expect(result.extent.width == 60)
        #expect(result.extent.height == 40)
        #expect(result.extent.origin == .zero)
    }
    
    @Test("Identity crop preserves image extent")
    func identityCrop() throws {

        let image = makeImage(
            width: 120,
            height: 80
        )

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                cropRect: .identity
            )
        )

        #expect(result.extent == image.extent)
    }
    
    @Test("Crop supports odd image dimensions")
    func cropOddDimensions() throws {

        let image = makeImage(
            width: 121,
            height: 91
        )

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                cropRect: PhotoCropRect(
                    x: 0,
                    y: 0,
                    width: 0.5,
                    height: 0.5
                )
            )
        )

        #expect(result.extent.width == 61)
        #expect(result.extent.height == 46)
        #expect(result.extent.origin == .zero)
    }
    
    @Test("Crop normalizes non-zero image origins")
    func cropNonZeroOrigin() throws {

        let image = makeImage(
            width: 120,
            height: 80,
            origin: CGPoint(
                x: -50,
                y: 100
            )
        )

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                cropRect: PhotoCropRect(
                    x: 0.25,
                    y: 0.25,
                    width: 0.5,
                    height: 0.5
                )
            )
        )

        #expect(result.extent.width == 60)
        #expect(result.extent.height == 40)
        #expect(result.extent.origin == .zero)
    }
    
    @Test("Crop uses rotated image dimensions")
    func rotationThenCrop() throws {

        let image = makeImage(
            width: 120,
            height: 80
        )

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                rotation: .ninety,
                cropRect: PhotoCropRect(
                    x: 0,
                    y: 0,
                    width: 0.5,
                    height: 0.25
                )
            )
        )

        #expect(result.extent.width == 40)
        #expect(result.extent.height == 30)
        #expect(result.extent.origin == .zero)
    }
    
    @Test("Crop preserves at least one pixel")
    func minimumCropSize() throws {

        let image = makeImage(
            width: 120,
            height: 80
        )

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                cropRect: PhotoCropRect(
                    x: 0,
                    y: 0,
                    width: 0.001,
                    height: 0.001
                )
            )
        )

        #expect(result.extent.width == 1)
        #expect(result.extent.height == 1)
        #expect(result.extent.origin == .zero)
    }
    
    @Test("Crop avoids floating-point boundary expansion")
    func cropFloatingPointBoundary() throws {

        let image = makeImage(
            width: 1000,
            height: 1000
        )

        let result = try PhotoGeometryProcessor.apply(
            to: image,
            transform: PhotoTransform(
                cropRect: PhotoCropRect(
                    x: 0.1,
                    y: 0.1,
                    width: 0.2,
                    height: 0.2
                )
            )
        )

        #expect(result.extent.width == 200)
        #expect(result.extent.height == 200)
        #expect(result.extent.origin == .zero)
    }
    
}
