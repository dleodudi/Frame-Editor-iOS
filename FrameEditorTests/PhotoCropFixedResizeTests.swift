//
//  PhotoCropFixedResizeTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/22/26.
//

import Foundation
import CoreGraphics
import Testing

@testable import FrameEditor

@Suite("Photo Crop Fixed Resize Tests")
struct PhotoCropFixedResizeTests {

    private let imageSize = CGSize(
        width: 400,
        height: 400
    )

    private let initialCrop = PhotoCropRect(
        x: 0.25,
        y: 0.25,
        width: 0.5,
        height: 0.5
    )

    private let tolerance: CGFloat = 0.000001
    
    @Test("Free resize preserves existing behavior")
    func freeResizeCompatibility() {

        let translation = CGSize(
            width: 50,
            height: 30
        )

        let original = PhotoCropInteraction.resize(
            initialCrop,
            handle: .bottomRight,
            translation: translation,
            in: imageSize
        )

        let updated = PhotoCropInteraction.resize(
            initialCrop,
            handle: .bottomRight,
            translation: translation,
            in: imageSize,
            aspectRatio: .free
        )

        #expect(original == updated)
    }
    
    @Test("Square resize preserves equal dimensions")
    func squareResize() {

        let result = PhotoCropInteraction.resize(
            initialCrop,
            handle: .bottomRight,
            translation: CGSize(
                width: 50,
                height: 50
            ),
            in: imageSize,
            aspectRatio: .square
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        #expect(abs(rect.width - 250) < tolerance)
        #expect(abs(rect.height - 250) < tolerance)

        #expect(abs(rect.minX - 100) < tolerance)
        #expect(abs(rect.minY - 100) < tolerance)
    }
    
    @Test("Horizontal drag preserves square aspect ratio")
    func horizontalDrag() {

        let result = PhotoCropInteraction.resize(
            initialCrop,
            handle: .bottomRight,
            translation: CGSize(
                width: 100,
                height: 0
            ),
            in: imageSize,
            aspectRatio: .square
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        #expect(abs(rect.width - 250) < tolerance)
        #expect(abs(rect.height - 250) < tolerance)
    }
    
    @Test("Vertical drag preserves square aspect ratio")
    func verticalDrag() {

        let result = PhotoCropInteraction.resize(
            initialCrop,
            handle: .bottomRight,
            translation: CGSize(
                width: 0,
                height: 100
            ),
            in: imageSize,
            aspectRatio: .square
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        #expect(abs(rect.width - 250) < tolerance)
        #expect(abs(rect.height - 250) < tolerance)
    }
    
    @Test(
        "Fixed resize preserves selected aspect ratio",
        arguments: PhotoCropAspectRatio.allCases.filter {
            $0.isFixed
        }
    )
    func preservesAspectRatio(
        aspectRatio: PhotoCropAspectRatio
    ) throws {

        let fittedCrop = PhotoCropAspectRatioCalculator.apply(
            aspectRatio,
            to: initialCrop,
            in: imageSize
        )

        let result = PhotoCropInteraction.resize(
            fittedCrop,
            handle: .bottomRight,
            translation: CGSize(
                width: 40,
                height: 20
            ),
            in: imageSize,
            aspectRatio: aspectRatio
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        let expectedRatio = try #require(
            aspectRatio.ratio(for: imageSize)
        )

        #expect(
            abs(rect.width / rect.height - expectedRatio)
                < tolerance
        )
    }
    
    @Test(
        "Fixed resize preserves opposite corner",
        arguments: PhotoCropHandle.allCases
    )
    func preservesAnchor(
        handle: PhotoCropHandle
    ) {

        let originalRect = PhotoCropInteraction.screenRect(
            from: initialCrop,
            in: imageSize
        )

        let originalAnchor = handle.oppositePosition(
            in: originalRect
        )

        let result = PhotoCropInteraction.resize(
            initialCrop,
            handle: handle,
            translation: CGSize(
                width: 50 * handle.horizontalDirection,
                height: 50 * handle.verticalDirection
            ),
            in: imageSize,
            aspectRatio: .square
        )

        let resizedRect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        let resizedAnchor = handle.oppositePosition(
            in: resizedRect
        )

        #expect(
            abs(originalAnchor.x - resizedAnchor.x)
                < tolerance
        )

        #expect(
            abs(originalAnchor.y - resizedAnchor.y)
                < tolerance
        )

        #expect(
            abs(resizedRect.width - 250) < tolerance
        )

        #expect(
            abs(resizedRect.height - 250) < tolerance
        )
    }
    
    @Test(
        "Fixed resize stays within image bounds",
        arguments: PhotoCropHandle.allCases
    )
    func respectsImageBounds(
        handle: PhotoCropHandle
    ) {

        let result = PhotoCropInteraction.resize(
            initialCrop,
            handle: handle,
            translation: CGSize(
                width: 1000 * handle.horizontalDirection,
                height: 1000 * handle.verticalDirection
            ),
            in: imageSize,
            aspectRatio: .square
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        #expect(rect.minX >= -tolerance)
        #expect(rect.minY >= -tolerance)

        #expect(
            rect.maxX <= imageSize.width + tolerance
        )

        #expect(
            rect.maxY <= imageSize.height + tolerance
        )

        #expect(abs(rect.width - 300) < tolerance)
        #expect(abs(rect.height - 300) < tolerance)
    }
    
    @Test(
        "Fixed resize respects minimum dimensions",
        arguments: PhotoCropAspectRatio.allCases.filter {
            $0.isFixed
        }
    )
    func respectsMinimumSize(
        aspectRatio: PhotoCropAspectRatio
    ) throws {

        let fittedCrop = PhotoCropAspectRatioCalculator.apply(
            aspectRatio,
            to: initialCrop,
            in: imageSize
        )

        let result = PhotoCropInteraction.resize(
            fittedCrop,
            handle: .bottomRight,
            translation: CGSize(
                width: -1000,
                height: -1000
            ),
            in: imageSize,
            aspectRatio: aspectRatio,
            minimumSize: 44
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        let ratio = try #require(
            aspectRatio.ratio(for: imageSize)
        )

        #expect(rect.width >= 44 - tolerance)
        #expect(rect.height >= 44 - tolerance)

        #expect(
            abs(rect.width / rect.height - ratio)
                < tolerance
        )

        #expect(
            abs(min(rect.width, rect.height) - 44)
                < tolerance
        )
    }
    
    @Test(
        "Moving fixed crop preserves aspect ratio",
        arguments: PhotoCropAspectRatio.allCases.filter {
            $0.isFixed
        }
    )
    func movementPreservesRatio(
        aspectRatio: PhotoCropAspectRatio
    ) throws {

        let fittedCrop = PhotoCropAspectRatioCalculator.apply(
            aspectRatio,
            to: initialCrop,
            in: imageSize
        )

        let result = PhotoCropInteraction.move(
            fittedCrop,
            translation: CGSize(
                width: 50,
                height: -50
            ),
            in: imageSize
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        let ratio = try #require(
            aspectRatio.ratio(for: imageSize)
        )

        #expect(
            abs(rect.width / rect.height - ratio)
                < tolerance
        )
    }
    
    @Test(
        "Fixed resize supports rectangular images",
        arguments: PhotoCropAspectRatio.allCases.filter {
            $0.isFixed
        }
    )
    func rectangularImageResize(
        aspectRatio: PhotoCropAspectRatio
    ) throws {

        let rectangularSize = CGSize(
            width: 400,
            height: 300
        )

        let fittedCrop = PhotoCropAspectRatioCalculator.apply(
            aspectRatio,
            to: initialCrop,
            in: rectangularSize
        )

        let result = PhotoCropInteraction.resize(
            fittedCrop,
            handle: .bottomRight,
            translation: CGSize(
                width: 30,
                height: 20
            ),
            in: rectangularSize,
            aspectRatio: aspectRatio
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: rectangularSize
        )

        let expectedRatio = try #require(
            aspectRatio.ratio(for: rectangularSize)
        )

        #expect(
            abs(rect.width / rect.height - expectedRatio)
                < tolerance
        )

        #expect(
            rect.maxX <= rectangularSize.width + tolerance
        )

        #expect(
            rect.maxY <= rectangularSize.height + tolerance
        )
    }
    
    @Test("Small crop does not jump to minimum size")
    func smallCropDoesNotJump() {

        let smallCrop = PhotoCropRect(
            x: 0.25,
            y: 0.25,
            width: 0.05,
            height: 0.05
        )

        let result = PhotoCropInteraction.resize(
            smallCrop,
            handle: .bottomRight,
            translation: .zero,
            in: imageSize,
            aspectRatio: .square,
            minimumSize: 44
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        #expect(abs(rect.width - 20) < tolerance)
        #expect(abs(rect.height - 20) < tolerance)
    }
    
    @Test(
        "Invalid translation preserves crop state",
        arguments: [
            CGSize(
                width: CGFloat.infinity,
                height: 0
            ),
            CGSize(
                width: 0,
                height: CGFloat.nan
            )
        ]
    )
    func invalidTranslation(
        translation: CGSize
    ) {

        let result = PhotoCropInteraction.resize(
            initialCrop,
            handle: .bottomRight,
            translation: translation,
            in: imageSize,
            aspectRatio: .square
        )

        #expect(result == initialCrop)
    }
    
    @Test("Fixed resize rejects mismatched starting ratio")
    func mismatchedStartingRatio() {

        let result = PhotoCropInteraction.resize(
            initialCrop,
            handle: .bottomRight,
            translation: CGSize(
                width: 50,
                height: 50
            ),
            in: imageSize,
            aspectRatio: .sixteenNine
        )

        // 시작 영역은 1:1이므로 먼저
        // AspectRatioCalculator를 적용해야 한다.
        #expect(result == initialCrop)
    }
    
}
