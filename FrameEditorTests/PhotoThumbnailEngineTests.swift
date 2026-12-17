//
//  PhotoThumbnailEngineTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/15/26.
//

import Foundation
import Testing
import UIKit

@testable import FrameEditor

@Suite("PhotoThumbnailEngine Tests")
@MainActor
struct PhotoThumbnailEngineTests {

    private func makeImage(
        size: CGSize = CGSize(
            width: 800,
            height: 600
        )
    ) -> UIImage {

        let format = UIGraphicsImageRendererFormat()

        format.scale = 1

        format.opaque = true

        let renderer = UIGraphicsImageRenderer(
            size: size,
            format: format
        )

        return renderer.image { context in

            UIColor.red.setFill()

            context.fill(
                CGRect(
                    origin: .zero,
                    size: size
                )
            )
        }
    }
    
    private func pixelRGBA(
        from image: UIImage
    ) throws -> [UInt8] {

        let cgImage = try #require(image.cgImage)

        let colorSpace = try #require(
            CGColorSpace(name: CGColorSpace.sRGB)
        )

        var pixels = [UInt8](
            repeating: 0,
            count: 4
        )

        let didRender = pixels.withUnsafeMutableBytes {
            buffer -> Bool in

            guard let context = CGContext(
                data: buffer.baseAddress,
                width: 1,
                height: 1,
                bitsPerComponent: 8,
                bytesPerRow: 4,
                space: colorSpace,
                bitmapInfo:
                    CGImageAlphaInfo.premultipliedLast.rawValue
                    | CGBitmapInfo.byteOrder32Big.rawValue
            ) else {

                return false
            }

            context.draw(
                cgImage,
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

        return pixels
    }
    
    @Test("Generates thumbnails for all filters")
    func generatesAllThumbnails() async throws {

        let engine = PhotoThumbnailEngine()

        let image = makeImage()

        let thumbnails = try await engine.generateThumbnails(
            from: image,
            maxPixelSize: 256
        )

        #expect(
            thumbnails.count == PhotoFilter.allCases.count
        )

        for filter in PhotoFilter.allCases {

            #expect(thumbnails[filter] != nil)
        }
    }
    
    @Test("Thumbnail dimensions respect maximum pixel size")
    func respectsMaximumPixelSize() async throws {

        let engine = PhotoThumbnailEngine()

        let image = makeImage()

        let thumbnails = try await engine.generateThumbnails(
            from: image,
            maxPixelSize: 256
        )

        for thumbnail in thumbnails.values {

            let cgImage = try #require(
                thumbnail.cgImage
            )

            #expect(cgImage.width <= 256)

            #expect(cgImage.height <= 256)
        }
    }
    
    @Test("Thumbnail preserves aspect ratio")
    func preservesAspectRatio() async throws {

        let engine = PhotoThumbnailEngine()

        let image = makeImage(
            size: CGSize(
                width: 800,
                height: 600
            )
        )

        let thumbnails = try await engine.generateThumbnails(
            from: image,
            maxPixelSize: 256
        )

        let thumbnail = try #require(
            thumbnails[.original]
        )

        let cgImage = try #require(
            thumbnail.cgImage
        )

        #expect(cgImage.width == 256)

        #expect(cgImage.height == 192)
    }
    
    @Test("Small images are not upscaled")
    func avoidsUpscaling() async throws {

        let engine = PhotoThumbnailEngine()

        let image = makeImage(
            size: CGSize(
                width: 100,
                height: 80
            )
        )

        let thumbnails = try await engine.generateThumbnails(
            from: image,
            maxPixelSize: 256
        )

        let thumbnail = try #require(
            thumbnails[.original]
        )

        let cgImage = try #require(
            thumbnail.cgImage
        )

        #expect(cgImage.width == 100)

        #expect(cgImage.height == 80)
    }
    
    @Test("Thumbnail normalizes image orientation")
    func normalizesOrientation() async throws {

        let engine = PhotoThumbnailEngine()

        let baseImage = makeImage()

        let cgImage = try #require(
            baseImage.cgImage
        )

        let rotatedImage = UIImage(
            cgImage: cgImage,
            scale: 1,
            orientation: .right
        )

        let thumbnails = try await engine.generateThumbnails(
            from: rotatedImage,
            maxPixelSize: 256
        )

        let thumbnail = try #require(
            thumbnails[.original]
        )

        let result = try #require(
            thumbnail.cgImage
        )

        #expect(thumbnail.imageOrientation == .up)

        #expect(result.width == 192)

        #expect(result.height == 256)
    }
    
    @Test("Invalid image throws an error")
    func invalidImage() async {

        let engine = PhotoThumbnailEngine()

        await #expect(
            throws: PhotoEditingError.self
        ) {

            _ = try await engine.generateThumbnails(
                from: UIImage(),
                maxPixelSize: 256
            )
        }
    }
    
    @Test("Cancelled thumbnail generation throws CancellationError")
    func cancelledGeneration() async {

        let engine = PhotoThumbnailEngine()

        let image = makeImage()

        let task = Task {

            try await engine.generateThumbnails(
                from: image,
                maxPixelSize: 256
            )
        }

        task.cancel()

        await #expect(
            throws: CancellationError.self
        ) {

            _ = try await task.value
        }
    }
    
    @Test("Mono thumbnail contains grayscale pixels")
    func monoThumbnailIsGrayscale() async throws {

        let engine = PhotoThumbnailEngine()

        let thumbnails = try await engine.generateThumbnails(
            from: makeImage(),
            maxPixelSize: 256
        )

        let mono = try #require(thumbnails[.mono])

        let pixels = try pixelRGBA(from: mono)

        let red = Int(pixels[0])

        let green = Int(pixels[1])

        let blue = Int(pixels[2])

        #expect(abs(red - green) <= 3)

        #expect(abs(green - blue) <= 3)
    }
    
    @Test(
        "Thumbnail uses the same filter pipeline",
        arguments: PhotoFilter.allCases
    )
    func matchesMainFilterPipeline(
        filter: PhotoFilter
    ) async throws {

        let thumbnailEngine = PhotoThumbnailEngine()

        let editingEngine = PhotoEditingEngine()

        let thumbnails = try await thumbnailEngine
            .generateThumbnails(
                from: makeImage(),
                maxPixelSize: 256
            )

        let originalThumbnail = try #require(
            thumbnails[.original]
        )

        let actualThumbnail = try #require(
            thumbnails[filter]
        )

        var state = PhotoEditState.identity

        state.selectFilter(filter)

        let expectedThumbnail = try await editingEngine.render(
            image: originalThumbnail,
            state: state
        )

        let actualPixels = try pixelRGBA(
            from: actualThumbnail
        )

        let expectedPixels = try pixelRGBA(
            from: expectedThumbnail
        )

        for index in 0..<3 {

            let difference = abs(
                Int(actualPixels[index])
                - Int(expectedPixels[index])
            )

            #expect(difference <= 3)
        }
    }
    
}
