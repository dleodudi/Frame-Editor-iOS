//
//  PhotoCropRectTransformationTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/30/26.
//

import Foundation
import Testing

@testable import FrameEditor

@Suite("Photo Crop Rect Transformation Tests")
struct PhotoCropRectTransformationTests {

    private let cropRect = PhotoCropRect(
        x: 0.1,
        y: 0.2,
        width: 0.3,
        height: 0.4
    )

    private let tolerance = 0.000001

    // MARK: - Rotation

    @Test("Clockwise rotation transforms crop coordinates")
    func clockwiseRotation() {

        let result = cropRect.rotatedClockwise()

        expectRect(
            result,
            x: 0.4,
            y: 0.1,
            width: 0.4,
            height: 0.3
        )
    }

    @Test("Counterclockwise rotation transforms crop coordinates")
    func counterClockwiseRotation() {

        let result = cropRect.rotatedCounterClockwise()

        expectRect(
            result,
            x: 0.2,
            y: 0.6,
            width: 0.4,
            height: 0.3
        )
    }

    // MARK: - Reflection

    @Test("Horizontal flip transforms crop coordinates")
    func horizontalFlip() {

        let result = cropRect.flippedHorizontally()

        expectRect(
            result,
            x: 0.6,
            y: 0.2,
            width: 0.3,
            height: 0.4
        )
    }

    @Test("Vertical flip transforms crop coordinates")
    func verticalFlip() {

        let result = cropRect.flippedVertically()

        expectRect(
            result,
            x: 0.1,
            y: 0.4,
            width: 0.3,
            height: 0.4
        )
    }

    // MARK: - Reversibility

    @Test("Four clockwise rotations restore original crop")
    func fourClockwiseRotations() {

        var result = cropRect

        for _ in 0..<4 {

            result = result.rotatedClockwise()
        }

        expectEqual(result, cropRect)
    }

    @Test("Opposite rotations restore original crop")
    func oppositeRotations() {

        let result = cropRect
            .rotatedClockwise()
            .rotatedCounterClockwise()

        expectEqual(result, cropRect)
    }

    @Test("Double horizontal flip restores original crop")
    func doubleHorizontalFlip() {

        let result = cropRect
            .flippedHorizontally()
            .flippedHorizontally()

        expectEqual(result, cropRect)
    }

    @Test("Double vertical flip restores original crop")
    func doubleVerticalFlip() {

        let result = cropRect
            .flippedVertically()
            .flippedVertically()

        expectEqual(result, cropRect)
    }

    // MARK: - Identity

    @Test("Identity crop remains unchanged")
    func identityCrop() {

        let rect = PhotoCropRect.identity

        #expect(rect.rotatedClockwise().isIdentity)

        #expect(rect.rotatedCounterClockwise().isIdentity)

        #expect(rect.flippedHorizontally().isIdentity)

        #expect(rect.flippedVertically().isIdentity)
    }

    // MARK: - Helpers

    private func expectEqual(
        _ actual: PhotoCropRect,
        _ expected: PhotoCropRect
    ) {

        expectRect(
            actual,
            x: expected.x,
            y: expected.y,
            width: expected.width,
            height: expected.height
        )
    }

    private func expectRect(
        _ rect: PhotoCropRect,
        x: Double,
        y: Double,
        width: Double,
        height: Double
    ) {

        #expect(abs(rect.x - x) < tolerance)

        #expect(abs(rect.y - y) < tolerance)

        #expect(abs(rect.width - width) < tolerance)

        #expect(abs(rect.height - height) < tolerance)
    }
    
}
