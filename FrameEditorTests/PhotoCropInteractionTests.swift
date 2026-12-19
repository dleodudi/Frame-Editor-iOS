//
//  PhotoCropInteractionTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/19/26.
//

import Foundation
import CoreGraphics
import Testing

@testable import FrameEditor

@Suite("Photo Crop Interaction Tests")
struct PhotoCropInteractionTests {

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
    
    @Test("Converts normalized crop into screen coordinates")
    func screenCoordinateConversion() {

        let rect = PhotoCropInteraction.screenRect(
            from: initialCrop,
            in: imageSize
        )

        #expect(rect.minX == 100)
        #expect(rect.minY == 100)
        #expect(rect.width == 200)
        #expect(rect.height == 200)
    }
    
    @Test("Converts screen coordinates into normalized crop")
    func normalizedCoordinateConversion() {

        let rect = CGRect(
            x: 100,
            y: 100,
            width: 200,
            height: 200
        )

        let result = PhotoCropInteraction.normalizedRect(
            from: rect,
            in: imageSize
        )

        #expect(result == initialCrop)
    }
    
    @Test("Moves crop without changing its size")
    func moveCrop() {

        let result = PhotoCropInteraction.move(
            initialCrop,
            translation: CGSize(
                width: 50,
                height: -50
            ),
            in: imageSize
        )

        #expect(result.x == 0.375)
        #expect(result.y == 0.125)
        #expect(result.width == 0.5)
        #expect(result.height == 0.5)
    }
    
    @Test("Movement stays inside image bounds")
    func movementBoundary() {

        let result = PhotoCropInteraction.move(
            initialCrop,
            translation: CGSize(
                width: 1000,
                height: -1000
            ),
            in: imageSize
        )

        #expect(result.x == 0.5)
        #expect(result.y == 0)
        #expect(result.width == 0.5)
        #expect(result.height == 0.5)
    }
    
    @Test("Full image crop cannot move outside image")
    func identityCropMovement() {

        let result = PhotoCropInteraction.move(
            .identity,
            translation: CGSize(
                width: 100,
                height: 100
            ),
            in: imageSize
        )

        #expect(result.isIdentity)
    }
    
    @Test(
        "Resizing preserves the opposite corner",
        arguments: PhotoCropHandle.allCases
    )
    func resizePreservesOppositeCorner(
        handle: PhotoCropHandle
    ) {

        let originalRect = PhotoCropInteraction.screenRect(
            from: initialCrop,
            in: imageSize
        )

        let result = PhotoCropInteraction.resize(
            initialCrop,
            handle: handle,
            translation: CGSize(
                width: 50,
                height: 50
            ),
            in: imageSize
        )

        let resizedRect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        switch handle {

        case .topLeft:

            #expect(resizedRect.minX == 150)
            #expect(resizedRect.minY == 150)
            #expect(resizedRect.maxX == originalRect.maxX)
            #expect(resizedRect.maxY == originalRect.maxY)

        case .topRight:

            #expect(resizedRect.maxX == 350)
            #expect(resizedRect.minY == 150)
            #expect(resizedRect.minX == originalRect.minX)
            #expect(resizedRect.maxY == originalRect.maxY)

        case .bottomLeft:

            #expect(resizedRect.minX == 150)
            #expect(resizedRect.maxY == 350)
            #expect(resizedRect.maxX == originalRect.maxX)
            #expect(resizedRect.minY == originalRect.minY)

        case .bottomRight:

            #expect(resizedRect.maxX == 350)
            #expect(resizedRect.maxY == 350)
            #expect(resizedRect.minX == originalRect.minX)
            #expect(resizedRect.minY == originalRect.minY)
        }
    }
    
    @Test("Resize respects minimum crop size")
    func minimumCropSize() {

        let result = PhotoCropInteraction.resize(
            initialCrop,
            handle: .bottomRight,
            translation: CGSize(
                width: -1000,
                height: -1000
            ),
            in: imageSize,
            minimumSize: 44
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        #expect(abs(rect.width - 44) < 0.000001)
        #expect(abs(rect.height - 44) < 0.000001)
    }
    
    @Test("Resize cannot exceed image bounds")
    func resizeBoundary() {

        let result = PhotoCropInteraction.resize(
            initialCrop,
            handle: .bottomRight,
            translation: CGSize(
                width: 1000,
                height: 1000
            ),
            in: imageSize
        )

        let rect = PhotoCropInteraction.screenRect(
            from: result,
            in: imageSize
        )

        #expect(rect.maxX == imageSize.width)
        #expect(rect.maxY == imageSize.height)
    }
    
    @Test("Invalid canvas size preserves crop state")
    func invalidCanvasSize() {

        let result = PhotoCropInteraction.move(
            initialCrop,
            translation: CGSize(
                width: 100,
                height: 100
            ),
            in: .zero
        )

        #expect(result == initialCrop)
    }
    
}
