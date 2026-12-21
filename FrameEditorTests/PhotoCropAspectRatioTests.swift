//
//  PhotoCropAspectRatioTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/21/26.
//

import Foundation
import CoreGraphics
import Testing

@testable import FrameEditor

@Suite("Photo Crop Aspect Ratio Tests")
struct PhotoCropAspectRatioTests {

    private let imageSize = CGSize(
        width: 400,
        height: 300
    )

    private let tolerance: CGFloat = 0.000001
    
    @Test("Free aspect ratio has no constraint")
    func freeAspectRatio() {

        let ratio = PhotoCropAspectRatio.free

        #expect(ratio.ratio(for: imageSize) == nil)
        #expect(!ratio.isFixed)
    }
    
    @Test(
        "Fixed aspect ratios return correct values",
        arguments: [
            PhotoCropAspectRatio.square,
            .fourThree,
            .threeFour,
            .sixteenNine,
            .nineSixteen,
            .threeTwo,
            .twoThree
        ]
    )
    func fixedAspectRatio(
        aspectRatio: PhotoCropAspectRatio
    ) throws {

        let ratio = try #require(
            aspectRatio.ratio(for: imageSize)
        )

        let expected: CGFloat

        switch aspectRatio {

        case .square:
            expected = 1

        case .fourThree:
            expected = 4.0 / 3.0

        case .threeFour:
            expected = 3.0 / 4.0

        case .sixteenNine:
            expected = 16.0 / 9.0

        case .nineSixteen:
            expected = 9.0 / 16.0

        case .threeTwo:
            expected = 3.0 / 2.0

        case .twoThree:
            expected = 2.0 / 3.0

        case .free, .original:
            Issue.record("Unexpected aspect ratio")
            return
        }

        #expect(abs(ratio - expected) < tolerance)
        #expect(aspectRatio.isFixed)
    }
    
    @Test("Original aspect ratio uses image dimensions")
    func originalAspectRatio() throws {

        let ratio = try #require(
            PhotoCropAspectRatio.original.ratio(
                for: imageSize
            )
        )

        #expect(
            abs(ratio - 4.0 / 3.0) < tolerance
        )
    }
    
    @Test("Original ratio follows rotated image dimensions")
    func rotatedOriginalAspectRatio() throws {

        let rotatedSize = CGSize(
            width: 300,
            height: 400
        )

        let ratio = try #require(
            PhotoCropAspectRatio.original.ratio(
                for: rotatedSize
            )
        )

        #expect(
            abs(ratio - 0.75) < tolerance
        )
    }
    
    @Test("Free mode preserves existing crop region")
    func freePreservesCrop() {

        let cropRect = PhotoCropRect(
            x: 0.25,
            y: 0.25,
            width: 0.5,
            height: 0.5
        )

        let result = PhotoCropAspectRatioCalculator.apply(
            .free,
            to: cropRect,
            in: imageSize
        )

        #expect(result == cropRect)
    }
    
    @Test("Square crop produces equal image dimensions")
    func squareCrop() {

        let result = PhotoCropAspectRatioCalculator.apply(
            .square,
            to: .identity,
            in: imageSize
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        #expect(abs(rect.width - 300) < tolerance)
        #expect(abs(rect.height - 300) < tolerance)

        #expect(abs(rect.minX - 50) < tolerance)
        #expect(abs(rect.minY) < tolerance)
    }
    
    @Test("Landscape crop produces correct 16:9 dimensions")
    func landscapeCrop() {

        let result = PhotoCropAspectRatioCalculator.apply(
            .sixteenNine,
            to: .identity,
            in: imageSize
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        #expect(abs(rect.width - 400) < tolerance)
        #expect(abs(rect.height - 225) < tolerance)

        #expect(abs(rect.minX) < tolerance)
        #expect(abs(rect.minY - 37.5) < tolerance)
    }
    
    @Test("Portrait crop produces correct 9:16 dimensions")
    func portraitCrop() {

        let result = PhotoCropAspectRatioCalculator.apply(
            .nineSixteen,
            to: .identity,
            in: imageSize
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        #expect(abs(rect.width - 168.75) < tolerance)
        #expect(abs(rect.height - 300) < tolerance)

        #expect(abs(rect.minX - 115.625) < tolerance)
        #expect(abs(rect.minY) < tolerance)
    }
    
    @Test(
        "Crop matches selected aspect ratio",
        arguments: PhotoCropAspectRatio.allCases.filter {
            $0.isFixed
        }
    )
    func matchesSelectedAspectRatio(
        aspectRatio: PhotoCropAspectRatio
    ) throws {

        let result = PhotoCropAspectRatioCalculator.apply(
            aspectRatio,
            to: .identity,
            in: imageSize
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        let expectedRatio = try #require(
            aspectRatio.ratio(for: imageSize)
        )

        let actualRatio = rect.width / rect.height

        #expect(
            abs(actualRatio - expectedRatio) < tolerance
        )
    }
    
    @Test(
        "Aspect ratio changes preserve crop center",
        arguments: PhotoCropAspectRatio.allCases
    )
    func preservesCropCenter(
        aspectRatio: PhotoCropAspectRatio
    ) {

        let initialCrop = PhotoCropRect(
            x: 0.125,
            y: 0.25,
            width: 0.5,
            height: 0.5
        )

        let initialRect = PhotoCropInteraction.screenRect(
            from: initialCrop,
            in: imageSize
        )

        let result = PhotoCropAspectRatioCalculator.apply(
            aspectRatio,
            to: initialCrop,
            in: imageSize
        )

        let resultRect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        #expect(
            abs(resultRect.midX - initialRect.midX)
                < tolerance
        )

        #expect(
            abs(resultRect.midY - initialRect.midY)
                < tolerance
        )
    }
    
    @Test(
        "Aspect ratio fitting stays inside existing crop",
        arguments: PhotoCropAspectRatio.allCases
    )
    func staysInsideExistingCrop(
        aspectRatio: PhotoCropAspectRatio
    ) {

        let initialCrop = PhotoCropRect(
            x: 0.25,
            y: 0.25,
            width: 0.5,
            height: 0.5
        )

        let initialRect = PhotoCropInteraction.screenRect(
            from: initialCrop,
            in: imageSize
        )

        let result = PhotoCropAspectRatioCalculator.apply(
            aspectRatio,
            to: initialCrop,
            in: imageSize
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        #expect(
            rect.minX >= initialRect.minX - tolerance
        )

        #expect(
            rect.minY >= initialRect.minY - tolerance
        )

        #expect(
            rect.maxX <= initialRect.maxX + tolerance
        )

        #expect(
            rect.maxY <= initialRect.maxY + tolerance
        )
    }
    
    @Test(
        "Invalid image dimensions preserve crop state",
        arguments: [
            CGSize.zero,
            CGSize(width: 0, height: 300),
            CGSize(width: 400, height: 0),
            CGSize(width: -100, height: 300),
            CGSize(width: CGFloat.infinity, height: 300),
            CGSize(width: 400, height: CGFloat.nan)
        ]
    )
    func invalidImageSize(
        size: CGSize
    ) {

        let initialCrop = PhotoCropRect(
            x: 0.25,
            y: 0.25,
            width: 0.5,
            height: 0.5
        )

        let result = PhotoCropAspectRatioCalculator.apply(
            .square,
            to: initialCrop,
            in: size
        )

        #expect(result == initialCrop)

        #expect(
            PhotoCropAspectRatio.original.ratio(
                for: size
            ) == nil
        )
    }
    
    @Test(
        "Repeated aspect ratio application preserves region",
        arguments: PhotoCropAspectRatio.allCases
    )
    func repeatedAspectRatioApplication(
        aspectRatio: PhotoCropAspectRatio
    ) {

        let first = PhotoCropAspectRatioCalculator.apply(
            aspectRatio,
            to: .identity,
            in: imageSize
        )

        let second = PhotoCropAspectRatioCalculator.apply(
            aspectRatio,
            to: first,
            in: imageSize
        )

        let firstRect = PhotoCropInteraction.screenRect(
            from: first,
            in: imageSize
        )

        let secondRect = PhotoCropInteraction.screenRect(
            from: second,
            in: imageSize
        )

        #expect(
            abs(firstRect.minX - secondRect.minX)
                < tolerance
        )

        #expect(
            abs(firstRect.minY - secondRect.minY)
                < tolerance
        )

        #expect(
            abs(firstRect.width - secondRect.width)
                < tolerance
        )

        #expect(
            abs(firstRect.height - secondRect.height)
                < tolerance
        )
    }
    
}
