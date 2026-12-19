//
//  PhotoTransformRenderingTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/19/26.
//

import Foundation
import UIKit
import CoreImage
import Testing

@testable import FrameEditor

@Suite("PhotoTransform Rendering Tests")
@MainActor
struct PhotoTransformRenderingTests {

    private func makeImage(
        scale: CGFloat = 1
    ) -> UIImage {

        let format = UIGraphicsImageRendererFormat()

        format.scale = scale
        format.opaque = true
        format.preferredRange = .standard

        let renderer = UIGraphicsImageRenderer(
            size: CGSize(
                width: 120,
                height: 90
            ),
            format: format
        )

        return renderer.image { context in

            UIColor.red.setFill()

            context.fill(
                CGRect(
                    x: 0,
                    y: 0,
                    width: 60,
                    height: 45
                )
            )

            UIColor.green.setFill()

            context.fill(
                CGRect(
                    x: 60,
                    y: 0,
                    width: 60,
                    height: 45
                )
            )

            UIColor.blue.setFill()

            context.fill(
                CGRect(
                    x: 0,
                    y: 45,
                    width: 60,
                    height: 45
                )
            )

            UIColor.yellow.setFill()

            context.fill(
                CGRect(
                    x: 60,
                    y: 45,
                    width: 60,
                    height: 45
                )
            )
        }
    }
    
}

// MARK: - Pixel Helpers

private extension PhotoTransformRenderingTests {

    func pixelRGBA(
        from image: UIImage,
        x: Int,
        y: Int
    ) throws -> [UInt8] {

        let cgImage = try #require(
            image.cgImage
        )

        #expect(x >= 0)
        #expect(y >= 0)

        #expect(x < cgImage.width)
        #expect(y < cgImage.height)

        let croppedImage = try #require(
            cgImage.cropping(
                to: CGRect(
                    x: x,
                    y: y,
                    width: 1,
                    height: 1
                )
            )
        )

        var pixel = [UInt8](
            repeating: 0,
            count: 4
        )

        let colorSpace = try #require(
            CGColorSpace(
                name: CGColorSpace.sRGB
            )
        )

        let bitmapInfo =
            CGBitmapInfo.byteOrder32Big.rawValue
            | CGImageAlphaInfo.premultipliedLast.rawValue

        let didRender = pixel.withUnsafeMutableBytes {
            buffer -> Bool in

            guard let context = CGContext(
                data: buffer.baseAddress,
                width: 1,
                height: 1,
                bitsPerComponent: 8,
                bytesPerRow: 4,
                space: colorSpace,
                bitmapInfo: bitmapInfo
            ) else {

                return false
            }

            context.setBlendMode(.copy)

            context.draw(
                croppedImage,
                in: CGRect(
                    x: 0,
                    y: 0,
                    width: 1,
                    height: 1
                )
            )

            return true
        }

        try #require(didRender)

        return pixel
    }

    func quadrantPixels(
        from image: UIImage
    ) throws -> [[UInt8]] {

        let cgImage = try #require(
            image.cgImage
        )

        let width = cgImage.width
        let height = cgImage.height

        return try [

            // Top Left
            pixelRGBA(
                from: image,
                x: width / 4,
                y: height / 4
            ),

            // Top Right
            pixelRGBA(
                from: image,
                x: width * 3 / 4,
                y: height / 4
            ),

            // Bottom Left
            pixelRGBA(
                from: image,
                x: width / 4,
                y: height * 3 / 4
            ),

            // Bottom Right
            pixelRGBA(
                from: image,
                x: width * 3 / 4,
                y: height * 3 / 4
            )
        ]
    }

    func pixelsMatch(
        _ lhs: [UInt8],
        _ rhs: [UInt8],
        tolerance: Int = 3
    ) -> Bool {

        guard lhs.count == rhs.count else {

            return false
        }

        return zip(lhs, rhs).allSatisfy {

            abs(
                Int($0.0) - Int($0.1)
            ) <= tolerance
        }
    }
    
}

// MARK: - Rotation Tests

extension PhotoTransformRenderingTests {

    @Test(
        "Quarter-turn rotations move pixels correctly",
        arguments: PhotoRotation.allCases
    )
    func quarterTurnRotation(
        rotation: PhotoRotation
    ) async throws {

        let engine = PhotoEditingEngine()

        let original = makeImage()

        let originalPixels = try quadrantPixels(
            from: original
        )

        let state = PhotoEditState(
            transform: PhotoTransform(
                rotation: rotation
            )
        )

        let result = try await engine.render(
            image: original,
            state: state
        )

        let resultPixels = try quadrantPixels(
            from: result
        )

        let expectedOrder: [Int]

        switch rotation {

        case .zero:
            expectedOrder = [0, 1, 2, 3]

        case .ninety:
            expectedOrder = [2, 0, 3, 1]

        case .oneEighty:
            expectedOrder = [3, 2, 1, 0]

        case .twoSeventy:
            expectedOrder = [1, 3, 0, 2]
        }

        for (index, expectedIndex) in
            expectedOrder.enumerated() {

            #expect(
                pixelsMatch(
                    resultPixels[index],
                    originalPixels[expectedIndex]
                )
            )
        }

        let swapsDimensions =
            rotation == .ninety
            || rotation == .twoSeventy

        #expect(
            result.size.width
            == (swapsDimensions ? 90 : 120)
        )

        #expect(
            result.size.height
            == (swapsDimensions ? 120 : 90)
        )
    }
    
}

// MARK: - Reflection Tests

extension PhotoTransformRenderingTests {

    @Test("Horizontal flip moves pixels correctly")
    func horizontalFlip() async throws {

        let engine = PhotoEditingEngine()

        let original = makeImage()

        let originalPixels = try quadrantPixels(
            from: original
        )

        let result = try await engine.render(
            image: original,
            state: PhotoEditState(
                transform: PhotoTransform(
                    isFlippedHorizontally: true
                )
            )
        )

        let resultPixels = try quadrantPixels(
            from: result
        )

        let expectedOrder = [1, 0, 3, 2]

        for (index, expectedIndex) in
            expectedOrder.enumerated() {

            #expect(
                pixelsMatch(
                    resultPixels[index],
                    originalPixels[expectedIndex]
                )
            )
        }

        #expect(result.size == original.size)
    }

    @Test("Vertical flip moves pixels correctly")
    func verticalFlip() async throws {

        let engine = PhotoEditingEngine()

        let original = makeImage()

        let originalPixels = try quadrantPixels(
            from: original
        )

        let result = try await engine.render(
            image: original,
            state: PhotoEditState(
                transform: PhotoTransform(
                    isFlippedVertically: true
                )
            )
        )

        let resultPixels = try quadrantPixels(
            from: result
        )

        let expectedOrder = [2, 3, 0, 1]

        for (index, expectedIndex) in
            expectedOrder.enumerated() {

            #expect(
                pixelsMatch(
                    resultPixels[index],
                    originalPixels[expectedIndex]
                )
            )
        }

        #expect(result.size == original.size)
    }

    @Test("Both flips are equivalent to 180-degree rotation")
    func bothFlips() async throws {

        let engine = PhotoEditingEngine()

        let original = makeImage()

        let flippedImage = try await engine.render(
            image: original,
            state: PhotoEditState(
                transform: PhotoTransform(
                    isFlippedHorizontally: true,
                    isFlippedVertically: true
                )
            )
        )

        let rotatedImage = try await engine.render(
            image: original,
            state: PhotoEditState(
                transform: PhotoTransform(
                    rotation: .oneEighty
                )
            )
        )

        let flippedPixels = try quadrantPixels(
            from: flippedImage
        )

        let rotatedPixels = try quadrantPixels(
            from: rotatedImage
        )

        for index in 0..<4 {

            #expect(
                pixelsMatch(
                    flippedPixels[index],
                    rotatedPixels[index]
                )
            )
        }
    }
    
}

// MARK: - Straighten Tests

extension PhotoTransformRenderingTests {

    @Test("Straighten rotation preserves transparent corners")
    func straightenTransparency() async throws {

        let engine = PhotoEditingEngine()

        let original = makeImage()

        let result = try await engine.render(
            image: original,
            state: PhotoEditState(
                transform: PhotoTransform(
                    straightenAngle: 30
                )
            )
        )

        #expect(
            result.size.width > original.size.width
        )

        #expect(
            result.size.height > original.size.height
        )

        let cornerPixel = try pixelRGBA(
            from: result,
            x: 0,
            y: 0
        )

        // Alpha 채널 검증
        #expect(cornerPixel[3] <= 3)

        let cgImage = try #require(
            result.cgImage
        )

        let centerPixel = try pixelRGBA(
            from: result,
            x: cgImage.width / 2,
            y: cgImage.height / 2
        )

        // 이미지 내부는 불투명해야 함
        #expect(centerPixel[3] >= 252)
    }
    
}

// MARK: - Combined Transform Tests

extension PhotoTransformRenderingTests {

    @Test("Reflection is applied after rotation")
    func rotationThenReflection() async throws {

        let engine = PhotoEditingEngine()

        let original = makeImage()

        let originalPixels = try quadrantPixels(
            from: original
        )

        let result = try await engine.render(
            image: original,
            state: PhotoEditState(
                transform: PhotoTransform(
                    rotation: .ninety,
                    isFlippedHorizontally: true
                )
            )
        )

        let resultPixels = try quadrantPixels(
            from: result
        )

        let expectedOrder = [0, 2, 1, 3]

        for (index, expectedIndex) in
            expectedOrder.enumerated() {

            #expect(
                pixelsMatch(
                    resultPixels[index],
                    originalPixels[expectedIndex]
                )
            )
        }
    }
    
}

// MARK: - Pipeline Integration Tests

extension PhotoTransformRenderingTests {

    @Test("Filter and rotation are applied together")
    func filterAndRotation() async throws {

        let engine = PhotoEditingEngine()

        let original = makeImage()

        let filteredImage = try await engine.render(
            image: original,
            state: PhotoEditState(
                filter: .mono
            )
        )

        let filteredPixels = try quadrantPixels(
            from: filteredImage
        )

        let result = try await engine.render(
            image: original,
            state: PhotoEditState(
                filter: .mono,
                transform: PhotoTransform(
                    rotation: .ninety
                )
            )
        )

        let resultPixels = try quadrantPixels(
            from: result
        )

        let expectedOrder = [2, 0, 3, 1]

        for (index, expectedIndex) in
            expectedOrder.enumerated() {

            #expect(
                pixelsMatch(
                    resultPixels[index],
                    filteredPixels[expectedIndex]
                )
            )
        }

        #expect(result.size.width == 90)
        #expect(result.size.height == 120)
    }

    @Test("Rotation preserves UIImage scale")
    func preservesScale() async throws {

        let engine = PhotoEditingEngine()

        let original = makeImage(
            scale: 2
        )

        let result = try await engine.render(
            image: original,
            state: PhotoEditState(
                transform: PhotoTransform(
                    rotation: .ninety
                )
            )
        )

        #expect(result.scale == 2)

        #expect(result.size.width == 90)
        #expect(result.size.height == 120)

        let cgImage = try #require(
            result.cgImage
        )

        #expect(cgImage.width == 180)
        #expect(cgImage.height == 240)
    }

    @Test("Transform preserves original image")
    func preservesOriginalImage() async throws {

        let engine = PhotoEditingEngine()

        let original = makeImage()

        let before = try quadrantPixels(
            from: original
        )

        _ = try await engine.render(
            image: original,
            state: PhotoEditState(
                transform: PhotoTransform(
                    rotation: .ninety,
                    straightenAngle: 15,
                    isFlippedHorizontally: true
                )
            )
        )

        let after = try quadrantPixels(
            from: original
        )

        #expect(before == after)

        #expect(original.size.width == 120)
        #expect(original.size.height == 90)
    }
    
}

// MARK: - Crop Tests

extension PhotoTransformRenderingTests {
    
    @Test(
        "Crop extracts the correct image quadrant",
        arguments: [0, 1, 2, 3]
    )
    func cropQuadrant(
        index: Int
    ) async throws {

        let image = makeImage()

        let originalPixels = try quadrantPixels(
            from: image
        )

        let engine = PhotoEditingEngine()

        let cropRect = PhotoCropRect(
            x: index % 2 == 0 ? 0 : 0.5,
            y: index < 2 ? 0 : 0.5,
            width: 0.5,
            height: 0.5
        )

        var state = PhotoEditState.identity

        state.setCropRect(cropRect)

        let result = try await engine.render(
            image: image,
            state: state
        )

        let cgImage = try #require(result.cgImage)

        #expect(cgImage.width == 60)
        #expect(cgImage.height == 45)

        let resultPixel = try pixelRGBA(
            from: result,
            x: cgImage.width / 2,
            y: cgImage.height / 2
        )

        #expect(
            pixelsMatch(
                resultPixel,
                originalPixels[index]
            )
        )
    }
    
    @Test("Crop extracts the correct region after rotation")
    func cropAfterRotation() async throws {

        let image = makeImage()

        let originalPixels = try quadrantPixels(
            from: image
        )

        let engine = PhotoEditingEngine()

        var state = PhotoEditState.identity

        state.rotateClockwise()

        state.setCropRect(
            PhotoCropRect(
                x: 0,
                y: 0,
                width: 0.5,
                height: 0.5
            )
        )

        let result = try await engine.render(
            image: image,
            state: state
        )

        let cgImage = try #require(result.cgImage)

        #expect(cgImage.width == 45)
        #expect(cgImage.height == 60)

        let resultPixel = try pixelRGBA(
            from: result,
            x: cgImage.width / 2,
            y: cgImage.height / 2
        )

        // 시계 방향 90도 회전 후 좌측 상단은
        // 원본 이미지의 좌측 하단 영역이다.
        #expect(
            pixelsMatch(
                resultPixel,
                originalPixels[2]
            )
        )
    }
    
    @Test("Crop extracts the correct region after reflection")
    func cropAfterReflection() async throws {

        let image = makeImage()

        let originalPixels = try quadrantPixels(
            from: image
        )

        let engine = PhotoEditingEngine()

        var state = PhotoEditState.identity

        state.toggleHorizontalFlip()

        state.setCropRect(
            PhotoCropRect(
                x: 0,
                y: 0,
                width: 0.5,
                height: 0.5
            )
        )

        let result = try await engine.render(
            image: image,
            state: state
        )

        let cgImage = try #require(result.cgImage)

        #expect(cgImage.width == 60)
        #expect(cgImage.height == 45)

        let resultPixel = try pixelRGBA(
            from: result,
            x: cgImage.width / 2,
            y: cgImage.height / 2
        )

        // 좌우 반전 후 좌측 상단은
        // 원본 이미지의 우측 상단 영역이다.
        #expect(
            pixelsMatch(
                resultPixel,
                originalPixels[1]
            )
        )
    }
    
    @Test("Crop preserves original image scale")
    func cropPreservesScale() async throws {

        let image = makeImage(
            scale: 2
        )

        let engine = PhotoEditingEngine()

        var state = PhotoEditState.identity

        state.setCropRect(
            PhotoCropRect(
                x: 0,
                y: 0,
                width: 0.5,
                height: 0.5
            )
        )

        let result = try await engine.render(
            image: image,
            state: state
        )

        let cgImage = try #require(result.cgImage)

        #expect(result.scale == image.scale)

        #expect(cgImage.width == 120)
        #expect(cgImage.height == 90)
    }
    
}
