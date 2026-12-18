//
//  PhotoTransformTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/18/26.
//

import Foundation
import Testing

@testable import FrameEditor

@Suite("PhotoTransform Tests")
struct PhotoTransformTests {

    @Test("Initial transform is identity")
    func initialState() {

        let transform = PhotoTransform()

        #expect(transform.isIdentity)
        #expect(!transform.hasRotation)
        #expect(!transform.hasFlip)
        #expect(!transform.hasCrop)
    }

    @Test("Rotation updates transform state")
    func rotationUpdate() {

        var transform = PhotoTransform()

        transform.rotateClockwise()

        #expect(transform.rotation == .ninety)
        #expect(transform.hasRotation)
        #expect(!transform.isIdentity)
    }

    @Test("Straighten angle is clamped")
    func clampsStraightenAngle() {

        var transform = PhotoTransform()

        transform.setStraightenAngle(90)

        #expect(transform.straightenAngle == 45)

        transform.setStraightenAngle(-90)

        #expect(transform.straightenAngle == -45)
    }

    @Test("Non-finite angle restores default")
    func invalidStraightenAngle() {

        var transform = PhotoTransform()

        transform.setStraightenAngle(.nan)

        #expect(transform.straightenAngle == 0)

        transform.setStraightenAngle(.infinity)

        #expect(transform.straightenAngle == 0)
    }

    @Test("Rotation and straighten angles are combined")
    func combinedRotation() {

        var transform = PhotoTransform()

        transform.rotateClockwise()

        transform.setStraightenAngle(15)

        #expect(transform.totalRotationDegrees == 105)
    }

    @Test("Horizontal flip toggles independently")
    func horizontalFlip() {

        var transform = PhotoTransform()

        transform.toggleHorizontalFlip()

        #expect(transform.isFlippedHorizontally)
        #expect(!transform.isFlippedVertically)
        #expect(transform.hasFlip)

        transform.toggleHorizontalFlip()

        #expect(transform.isIdentity)
    }

    @Test("Vertical flip toggles independently")
    func verticalFlip() {

        var transform = PhotoTransform()

        transform.toggleVerticalFlip()

        #expect(transform.isFlippedVertically)
        #expect(!transform.isFlippedHorizontally)

        transform.toggleVerticalFlip()

        #expect(transform.isIdentity)
    }

    @Test("Crop updates transform state")
    func cropUpdate() {

        var transform = PhotoTransform()

        let crop = PhotoCropRect(
            x: 0.25,
            y: 0.25,
            width: 0.5,
            height: 0.5
        )

        transform.setCropRect(crop)

        #expect(transform.cropRect == crop)
        #expect(transform.hasCrop)
        #expect(!transform.isIdentity)
    }

    @Test("Reset straighten preserves base rotation")
    func resetStraighten() {

        var transform = PhotoTransform(
            rotation: .ninety,
            straightenAngle: 15
        )

        transform.resetStraighten()

        #expect(transform.rotation == .ninety)
        #expect(transform.straightenAngle == 0)
    }

    @Test("Reset crop preserves other transformations")
    func resetCrop() {

        var transform = PhotoTransform(
            rotation: .ninety,
            isFlippedHorizontally: true,
            cropRect: PhotoCropRect(
                x: 0.25,
                y: 0.25,
                width: 0.5,
                height: 0.5
            )
        )

        transform.resetCrop()

        #expect(!transform.hasCrop)
        #expect(transform.rotation == .ninety)
        #expect(transform.isFlippedHorizontally)
    }

    @Test("Reset all restores identity")
    func resetAll() {

        var transform = PhotoTransform(
            rotation: .ninety,
            straightenAngle: 15,
            isFlippedHorizontally: true,
            isFlippedVertically: true
        )

        transform.resetAll()

        #expect(transform.isIdentity)
    }

    @Test("Transform uses value semantics")
    func valueSemantics() {

        let original = PhotoTransform.identity

        var copy = original

        copy.rotateClockwise()

        #expect(original.isIdentity)
        #expect(!copy.isIdentity)
    }

    @Test("Transform survives Codable round trip")
    func codableRoundTrip() throws {

        let transform = PhotoTransform(
            rotation: .ninety,
            straightenAngle: 15,
            isFlippedHorizontally: true,
            cropRect: PhotoCropRect(
                x: 0.25,
                y: 0.25,
                width: 0.5,
                height: 0.5
            )
        )

        let data = try JSONEncoder().encode(transform)

        let decoded = try JSONDecoder().decode(
            PhotoTransform.self,
            from: data
        )

        #expect(decoded == transform)
    }

    @Test("Decoded straighten angle is clamped")
    func validatesDecodedAngle() throws {

        let json = """
        {
            "straightenAngle": 100
        }
        """

        let transform = try JSONDecoder().decode(
            PhotoTransform.self,
            from: Data(json.utf8)
        )

        #expect(transform.straightenAngle == 45)
    }
    
    @Test(
        "Rotation direction depends on reflection parity",
        arguments: [false, true],
        [false, true]
    )
    func rotationDirection(
        horizontal: Bool,
        vertical: Bool
    ) {

        let transform = PhotoTransform(
            isFlippedHorizontally: horizontal,
            isFlippedVertically: vertical
        )

        #expect(
            transform.isRotationDirectionReversed
                == (horizontal != vertical)
        )
    }
    
    @Test(
        "Clockwise rotation respects reflection state",
        arguments: [false, true],
        [false, true]
    )
    func clockwiseRotationWithReflection(
        horizontal: Bool,
        vertical: Bool
    ) {

        var transform = PhotoTransform(
            isFlippedHorizontally: horizontal,
            isFlippedVertically: vertical
        )

        transform.rotateClockwise()

        let expectedRotation: PhotoRotation =
            horizontal != vertical
                ? .twoSeventy
                : .ninety

        #expect(transform.rotation == expectedRotation)

        #expect(transform.displayRotationDegrees == 90)
    }
    
    @Test(
        "Counterclockwise rotation respects reflection state",
        arguments: [false, true],
        [false, true]
    )
    func counterClockwiseRotationWithReflection(
        horizontal: Bool,
        vertical: Bool
    ) {

        var transform = PhotoTransform(
            isFlippedHorizontally: horizontal,
            isFlippedVertically: vertical
        )

        transform.rotateCounterClockwise()

        let expectedRotation: PhotoRotation =
            horizontal != vertical
                ? .ninety
                : .twoSeventy

        #expect(transform.rotation == expectedRotation)

        #expect(transform.displayRotationDegrees == 270)
    }
    
    @Test(
        "Straighten angle respects reflection state",
        arguments: [false, true],
        [false, true]
    )
    func straightenWithReflection(
        horizontal: Bool,
        vertical: Bool
    ) {

        var transform = PhotoTransform(
            isFlippedHorizontally: horizontal,
            isFlippedVertically: vertical
        )

        transform.setDisplayStraightenAngle(15)

        let expectedAngle: Double =
            horizontal != vertical ? -15 : 15

        #expect(transform.straightenAngle == expectedAngle)

        #expect(transform.displayStraightenAngle == 15)
    }
    
    @Test("Display straighten angle respects valid range")
    func displayStraightenClamping() {

        var transform = PhotoTransform(
            isFlippedHorizontally: true
        )

        transform.setDisplayStraightenAngle(100)

        #expect(transform.straightenAngle == -45)
        #expect(transform.displayStraightenAngle == 45)

        transform.setDisplayStraightenAngle(-100)

        #expect(transform.straightenAngle == 45)
        #expect(transform.displayStraightenAngle == -45)
    }
    
    @Test("Reset straighten preserves reflection state")
    func resetDisplayStraighten() {

        var transform = PhotoTransform(
            isFlippedHorizontally: true
        )

        transform.setDisplayStraightenAngle(20)

        transform.resetStraighten()

        #expect(transform.straightenAngle == 0)
        #expect(transform.displayStraightenAngle == 0)
        #expect(transform.isFlippedHorizontally)
    }
    
}
