//
//  PhotoRatationTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/18/26.
//

import Foundation
import Testing

@testable import FrameEditor

@Suite("PhotoRotation Tests")
struct PhotoRotationTests {

    @Test("Initial rotation is identity")
    func identityRotation() {

        #expect(PhotoRotation.zero.isIdentity)
    }

    @Test("Clockwise rotation advances by 90 degrees")
    func clockwiseRotation() {

        #expect(
            PhotoRotation.zero.clockwise == .ninety
        )

        #expect(
            PhotoRotation.ninety.clockwise == .oneEighty
        )

        #expect(
            PhotoRotation.oneEighty.clockwise == .twoSeventy
        )

        #expect(
            PhotoRotation.twoSeventy.clockwise == .zero
        )
    }

    @Test("Counterclockwise rotation advances correctly")
    func counterClockwiseRotation() {

        #expect(
            PhotoRotation.zero.counterClockwise == .twoSeventy
        )

        #expect(
            PhotoRotation.twoSeventy.counterClockwise == .oneEighty
        )

        #expect(
            PhotoRotation.oneEighty.counterClockwise == .ninety
        )

        #expect(
            PhotoRotation.ninety.counterClockwise == .zero
        )
    }

    @Test(
        "Four clockwise rotations restore original state",
        arguments: PhotoRotation.allCases
    )
    func fullRotation(
        initialRotation: PhotoRotation
    ) {

        var rotation = initialRotation

        for _ in 0..<4 {

            rotation = rotation.clockwise
        }

        #expect(rotation == initialRotation)
    }

    @Test("Degrees convert to radians")
    func radiansConversion() {

        #expect(
            abs(
                PhotoRotation.ninety.radians - .pi / 2
            ) < 0.000001
        )
    }
    
}
