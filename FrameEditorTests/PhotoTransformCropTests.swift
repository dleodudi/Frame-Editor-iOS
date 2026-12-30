//
//  PhotoTransformCropTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/30/26.
//

import Foundation
import Testing

@testable import FrameEditor

@Suite("Photo Transform Crop Tests")
struct PhotoTransformCropTests {

    private let tolerance = 0.000001

    private let cropRect = PhotoCropRect(
        x: 0.1,
        y: 0.2,
        width: 0.3,
        height: 0.4
    )

    // MARK: - Rotation

    @Test("Clockwise rotation also rotates crop")
    func clockwiseRotation() {

        var transform = makeTransform()

        transform.rotateClockwise()

        #expect(transform.rotation == .ninety)

        expectEqual(
            transform.cropRect,
            cropRect.rotatedClockwise()
        )
    }

    @Test("Counterclockwise rotation also rotates crop")
    func counterClockwiseRotation() {

        var transform = makeTransform()

        transform.rotateCounterClockwise()

        #expect(transform.rotation == .twoSeventy)

        expectEqual(
            transform.cropRect,
            cropRect.rotatedCounterClockwise()
        )
    }

    // MARK: - Reflection

    @Test("Horizontal flip also flips crop")
    func horizontalFlip() {

        var transform = makeTransform()

        transform.toggleHorizontalFlip()

        #expect(transform.isFlippedHorizontally)

        expectEqual(
            transform.cropRect,
            cropRect.flippedHorizontally()
        )
    }

    @Test("Vertical flip also flips crop")
    func verticalFlip() {

        var transform = makeTransform()

        transform.toggleVerticalFlip()

        #expect(transform.isFlippedVertically)

        expectEqual(
            transform.cropRect,
            cropRect.flippedVertically()
        )
    }

    // MARK: - Combined Transformation

    @Test("Clockwise crop rotation follows display direction after flip")
    func clockwiseRotationAfterFlip() {

        var transform = makeTransform()

        transform.toggleHorizontalFlip()

        let previousCrop = transform.cropRect

        transform.rotateClockwise()

        #expect(transform.rotation == .twoSeventy)

        expectEqual(
            transform.cropRect,
            previousCrop.rotatedClockwise()
        )
    }

    @Test("Counterclockwise crop rotation follows display direction after flip")
    func counterClockwiseRotationAfterFlip() {

        var transform = makeTransform()

        transform.toggleVerticalFlip()

        let previousCrop = transform.cropRect

        transform.rotateCounterClockwise()

        #expect(transform.rotation == .ninety)

        expectEqual(
            transform.cropRect,
            previousCrop.rotatedCounterClockwise()
        )
    }

    // MARK: - Regression

    @Test("Square crop preserves dimensions after rotation")
    func squareCropPreservesDimensions() {

        let originalWidth = 1668.0
        let originalHeight = 2500.0

        let normalizedHeight =
            originalWidth / originalHeight

        var transform = PhotoTransform.identity

        transform.setCropRect(
            PhotoCropRect(
                x: 0,
                y: (1 - normalizedHeight) / 2,
                width: 1,
                height: normalizedHeight
            )
        )

        transform.rotateClockwise()

        let croppedWidth =
            originalHeight * transform.cropRect.width

        let croppedHeight =
            originalWidth * transform.cropRect.height

        #expect(abs(croppedWidth - 1668) < tolerance)

        #expect(abs(croppedHeight - 1668) < tolerance)
    }

    @Test("Four rotations restore crop and rotation")
    func fourRotations() {

        var transform = makeTransform()

        for _ in 0..<4 {

            transform.rotateClockwise()
        }

        #expect(transform.rotation == .zero)

        expectEqual(transform.cropRect, cropRect)
    }

    @Test("Transforming identity crop preserves identity crop")
    func identityCrop() {

        var transform = PhotoTransform.identity

        transform.rotateClockwise()
        transform.toggleHorizontalFlip()
        transform.toggleVerticalFlip()
        transform.rotateCounterClockwise()

        #expect(transform.cropRect.isIdentity)
    }

    // MARK: - Helpers

    private func makeTransform() -> PhotoTransform {

        var transform = PhotoTransform.identity

        transform.setCropRect(cropRect)

        return transform
    }

    private func expectEqual(
        _ actual: PhotoCropRect,
        _ expected: PhotoCropRect
    ) {

        #expect(abs(actual.x - expected.x) < tolerance)

        #expect(abs(actual.y - expected.y) < tolerance)

        #expect(abs(actual.width - expected.width) < tolerance)

        #expect(abs(actual.height - expected.height) < tolerance)
    }
    
    // MARK: - Reset Rotation

    @Test("Reset clockwise rotation restores crop")
    func resetClockwiseRotation() {

        var transform = makeTransform()

        transform.rotateClockwise()

        transform.resetRotation()

        #expect(transform.rotation == .zero)

        expectEqual(transform.cropRect, cropRect)
    }

    @Test("Reset counterclockwise rotation restores crop")
    func resetCounterClockwiseRotation() {

        var transform = makeTransform()

        transform.rotateCounterClockwise()

        transform.resetRotation()

        #expect(transform.rotation == .zero)

        expectEqual(transform.cropRect, cropRect)
    }

    @Test("Reset 180 degree rotation restores crop")
    func resetHalfRotation() {

        var transform = makeTransform()

        transform.rotateClockwise()

        transform.rotateClockwise()

        transform.resetRotation()

        #expect(transform.rotation == .zero)

        expectEqual(transform.cropRect, cropRect)
    }
    
    // MARK: - Reset Reflection

    @Test("Reset horizontal flip restores crop")
    func resetHorizontalFlip() {

        var transform = makeTransform()

        transform.toggleHorizontalFlip()

        transform.resetFlip()

        #expect(!transform.isFlippedHorizontally)

        expectEqual(transform.cropRect, cropRect)
    }

    @Test("Reset vertical flip restores crop")
    func resetVerticalFlip() {

        var transform = makeTransform()

        transform.toggleVerticalFlip()

        transform.resetFlip()

        #expect(!transform.isFlippedVertically)

        expectEqual(transform.cropRect, cropRect)
    }

    @Test("Reset both flips restores crop")
    func resetBothFlips() {

        var transform = makeTransform()

        transform.toggleHorizontalFlip()

        transform.toggleVerticalFlip()

        transform.resetFlip()

        #expect(!transform.hasFlip)

        expectEqual(transform.cropRect, cropRect)
    }
    
    // MARK: - Reset Combined Transformation

    @Test(
        "Reset rotation and flip restores crop",
        arguments: [0, 1, 2, 3],
        [
            (false, false),
            (true, false),
            (false, true),
            (true, true)
        ]
    )
    func resetCombinedTransformation(
        rotationCount: Int,
        flips: (horizontal: Bool, vertical: Bool)
    ) {

        var transform = makeTransform()

        for _ in 0..<rotationCount {

            transform.rotateClockwise()
        }

        if flips.horizontal {

            transform.toggleHorizontalFlip()
        }

        if flips.vertical {

            transform.toggleVerticalFlip()
        }

        transform.resetRotationAndFlip()

        #expect(!transform.hasRotation)

        #expect(!transform.hasFlip)

        expectEqual(transform.cropRect, cropRect)
    }
    
    @Test(
        "Reset rotation preserves active reflection",
        arguments: [false, true],
        [false, true]
    )
    func resetRotationWithReflection(
        horizontalFlip: Bool,
        verticalFlip: Bool
    ) {

        var transform = makeTransform()

        if horizontalFlip {

            transform.toggleHorizontalFlip()
        }

        if verticalFlip {

            transform.toggleVerticalFlip()
        }

        let expectedCrop = transform.cropRect

        transform.rotateClockwise()

        transform.resetRotation()

        #expect(transform.rotation == .zero)

        #expect(
            transform.isFlippedHorizontally == horizontalFlip
        )

        #expect(
            transform.isFlippedVertically == verticalFlip
        )

        expectEqual(transform.cropRect, expectedCrop)
    }
    
    // MARK: - Reset Regression

    @Test("Reset rotation preserves square crop dimensions")
    func resetPreservesSquareCropDimensions() {

        let originalWidth = 1668.0

        let originalHeight = 2500.0

        let normalizedHeight =
            originalWidth / originalHeight

        let squareCrop = PhotoCropRect(
            x: 0,
            y: (1 - normalizedHeight) / 2,
            width: 1,
            height: normalizedHeight
        )

        var transform = PhotoTransform.identity

        transform.setCropRect(squareCrop)

        transform.rotateClockwise()

        transform.resetRotationAndFlip()

        let croppedWidth =
            originalWidth * transform.cropRect.width

        let croppedHeight =
            originalHeight * transform.cropRect.height

        #expect(abs(croppedWidth - 1668) < tolerance)

        #expect(abs(croppedHeight - 1668) < tolerance)

        expectEqual(transform.cropRect, squareCrop)
    }
    
}
