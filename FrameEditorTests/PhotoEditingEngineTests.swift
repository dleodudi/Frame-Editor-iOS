//
//  PhotoEditingEngineTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/10/26.
//

import Foundation
import Testing
import UIKit
import CoreImage

@testable import FrameEditor

@Suite("PhotoEditingEngine Tests")
@MainActor
struct PhotoEditingEngineTests {

    // MARK: - Test Helpers

    private func makeImage(
        color: UIColor = .gray,
        size: CGSize = CGSize(
            width: 100,
            height: 100
        ),
        scale: CGFloat = 1
    ) -> UIImage {

        let format = UIGraphicsImageRendererFormat()

        format.scale = scale

        format.opaque = true

        format.preferredRange = .standard

        let renderer = UIGraphicsImageRenderer(
            size: size,
            format: format
        )

        return renderer.image { context in

            color.setFill()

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

        let cgImage = try #require(
            image.cgImage
        )

        var pixel = [UInt8](
            repeating: 0,
            count: 4
        )

        let didRender = pixel.withUnsafeMutableBytes { buffer in

            guard let context = CGContext(
                data: buffer.baseAddress,
                width: 1,
                height: 1,
                bitsPerComponent: 8,
                bytesPerRow: 4,
                space: CGColorSpace(
                    name: CGColorSpace.sRGB
                )!,
                bitmapInfo:
                    CGBitmapInfo.byteOrder32Big.rawValue |
                    CGImageAlphaInfo.premultipliedLast.rawValue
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

        return pixel
        
    }
    
    @Test("Identity adjustment returns original image")
    func identityReturnsOriginalImage() async throws {

        let engine = PhotoEditingEngine()

        let originalImage = makeImage()

        let result = try await engine.render(
            image: originalImage,
            adjustment: .identity
        )

        #expect(result === originalImage)
        
    }
    
    @Test("Brightness increases pixel values")
    func brightnessAdjustment() async throws {

        let engine = PhotoEditingEngine()

        let originalImage = makeImage(
            color: UIColor(
                white: 0.4,
                alpha: 1
            )
        )

        let adjustment = PhotoAdjustment(
            brightness: 0.2
        )

        let result = try await engine.render(
            image: originalImage,
            adjustment: adjustment
        )

        let originalPixel = try pixelRGBA(
            from: originalImage
        )

        let editedPixel = try pixelRGBA(
            from: result
        )

        #expect(editedPixel[0] > originalPixel[0])

        #expect(editedPixel[1] > originalPixel[1])

        #expect(editedPixel[2] > originalPixel[2])

        #expect(result !== originalImage)
        
    }
    
    @Test("Contrast increases tonal separation")
    func contrastAdjustment() async throws {

        let engine = PhotoEditingEngine()

        let darkImage = makeImage(
            color: UIColor(
                white: 0.2,
                alpha: 1
            )
        )

        let brightImage = makeImage(
            color: UIColor(
                white: 0.9,
                alpha: 1
            )
        )

        let adjustment = PhotoAdjustment(
            contrast: 1.5
        )

        let editedDarkImage = try await engine.render(
            image: darkImage,
            adjustment: adjustment
        )

        let editedBrightImage = try await engine.render(
            image: brightImage,
            adjustment: adjustment
        )

        let originalDark = try pixelRGBA(
            from: darkImage
        )

        let originalBright = try pixelRGBA(
            from: brightImage
        )

        let editedDark = try pixelRGBA(
            from: editedDarkImage
        )

        let editedBright = try pixelRGBA(
            from: editedBrightImage
        )

        let originalDifference =
            Int(originalBright[0]) -
            Int(originalDark[0])

        let editedDifference =
            Int(editedBright[0]) -
            Int(editedDark[0])

        #expect(editedDifference > originalDifference)
        
    }
    
    @Test("Zero saturation produces grayscale")
    func saturationAdjustment() async throws {

        let engine = PhotoEditingEngine()

        let originalImage = makeImage(
            color: .red
        )

        let adjustment = PhotoAdjustment(
            saturation: 0.0
        )

        let result = try await engine.render(
            image: originalImage,
            adjustment: adjustment
        )

        let pixel = try pixelRGBA(
            from: result
        )

        let red = Int(pixel[0])

        let green = Int(pixel[1])

        let blue = Int(pixel[2])

        #expect(abs(red - green) <= 2)

        #expect(abs(green - blue) <= 2)
        
    }
    
    @Test("Rendering preserves image size and scale")
    func preservesImageSize() async throws {

        let engine = PhotoEditingEngine()

        let originalImage = makeImage(
            size: CGSize(
                width: 120,
                height: 80
            ),
            scale: 2
        )

        let adjustment = PhotoAdjustment(
            brightness: 0.2
        )

        let result = try await engine.render(
            image: originalImage,
            adjustment: adjustment
        )

        let originalCGImage = try #require(
            originalImage.cgImage
        )

        let resultCGImage = try #require(
            result.cgImage
        )

        #expect(result.size == originalImage.size)

        #expect(result.scale == originalImage.scale)

        #expect(
            resultCGImage.width ==
            originalCGImage.width
        )

        #expect(
            resultCGImage.height ==
            originalCGImage.height
        )
        
    }
    
    @Test("Rendering normalizes image orientation")
    func normalizesOrientation() async throws {

        let engine = PhotoEditingEngine()

        let baseImage = makeImage(
            size: CGSize(
                width: 120,
                height: 80
            )
        )

        let cgImage = try #require(
            baseImage.cgImage
        )

        let rotatedImage = UIImage(
            cgImage: cgImage,
            scale: 1,
            orientation: .right
        )

        let result = try await engine.render(
            image: rotatedImage,
            adjustment: PhotoAdjustment(
                brightness: 0.1
            )
        )

        let resultCGImage = try #require(
            result.cgImage
        )

        #expect(result.imageOrientation == .up)

        #expect(resultCGImage.width == 80)

        #expect(resultCGImage.height == 120)
        
    }
    
    @Test("Rendering preserves original image")
    func preservesOriginalImage() async throws {

        let engine = PhotoEditingEngine()

        let originalImage = makeImage(
            color: .gray
        )

        let before = try pixelRGBA(
            from: originalImage
        )

        _ = try await engine.render(
            image: originalImage,
            adjustment: PhotoAdjustment(
                brightness: 0.4,
                contrast: 1.5,
                saturation: 0.5
            )
        )

        let after = try pixelRGBA(
            from: originalImage
        )

        #expect(before == after)
        
    }
    
    @Test("Invalid image throws editing error")
    func invalidImage() async {

        let engine = PhotoEditingEngine()

        let originalImage = UIImage()

        do {

            _ = try await engine.render(
                image: originalImage,
                adjustment: PhotoAdjustment(
                    brightness: 0.2
                )
            )

            Issue.record(
                "Expected invalidInputImage error."
            )

        } catch PhotoEditingError.invalidInputImage {

            // Expected error

        } catch {

            Issue.record(
                "Unexpected error: \(error)"
            )
            
        }
        
    }
    
    @Test("Cancelled rendering throws cancellation error")
    func cancelledRendering() async {

        let engine = PhotoEditingEngine()

        let image = makeImage()

        let adjustment = PhotoAdjustment(
            brightness: 0.2
        )

        let task = Task { @MainActor in

            try await engine.render(
                image: image,
                adjustment: adjustment
            )
        }

        task.cancel()

        do {

            _ = try await task.value

            Issue.record(
                "Expected CancellationError."
            )

        } catch is CancellationError {

            // Expected error

        } catch {

            Issue.record(
                "Unexpected error: \(error)"
            )
        }
        
    }
    
}
