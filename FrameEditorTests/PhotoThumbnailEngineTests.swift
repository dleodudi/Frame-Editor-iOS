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
    
}
