//
//  PhotoFilterRenderingTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/12/26.
//

import Foundation
import Testing
import UIKit
import CoreImage

@testable import FrameEditor

@Suite("PhotoFilter Rendering Tests")
@MainActor
struct PhotoFilterRenderingTests {

    /// 테스트용 이미지 생성
    private func makeImage(
        color: UIColor = .red,
        size: CGSize = CGSize(
            width: 100,
            height: 100
        )
    ) -> UIImage {
        
        let format = UIGraphicsImageRendererFormat()
        
        format.scale = 1
        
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
    
    /// 픽셀 추출 메서드
    private func pixelRGBA(
        from image: UIImage
    ) throws -> [UInt8] {
        
        let cgImage = try #require(
            image.cgImage
        )
        
        var pixels = [UInt8](
            repeating: 0,
            count: 4
        )
        
        let didRender = pixels.withUnsafeMutableBytes { buffer in
            
            guard let colorSpace = CGColorSpace(
                name: CGColorSpace.sRGB
            ) else {
                
                return false
                
            }
            
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: 1,
                height: 1,
                bitsPerComponent: 8,
                bytesPerRow: 4,
                space: colorSpace,
                bitmapInfo:
                    CGBitmapInfo.byteOrder32Big.rawValue
                    | CGImageAlphaInfo
                        .premultipliedLast.rawValue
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
        
        #expect(didRender)
        
        return pixels
        
    }
    
    @Test("Identity state returns original image")
    func originalFilter() async throws {

        let original = makeImage()

        let engine = PhotoEditingEngine()

        let result = try await engine.render(
            image: original,
            state: .identity
        )

        #expect(result === original)
        
    }
    
    @Test(
        "All filters render successfully",
        arguments: PhotoFilter.allCases
    )
    func renderAllFilters(
        filter: PhotoFilter
    ) async throws {

        let original = makeImage(
            color: UIColor(
                red: 0.6,
                green: 0.4,
                blue: 0.3,
                alpha: 1
            )
        )

        let engine = PhotoEditingEngine()

        let state = PhotoEditState(
            filter: filter
        )

        let result = try await engine.render(
            image: original,
            state: state
        )

        #expect(result.size == original.size)

        #expect(result.scale == original.scale)

        if filter == .original {

            #expect(result === original)

        } else {

            #expect(result !== original)

            #expect(result.cgImage != nil)
        }
        
    }
    
    @Test(
        "Monochrome filters remove color",
        arguments: [
            PhotoFilter.mono,
            PhotoFilter.noir
        ]
    )
    func monochromeFilters(
        filter: PhotoFilter
    ) async throws {

        let original = makeImage(
            color: .red
        )

        let engine = PhotoEditingEngine()

        let result = try await engine.render(
            image: original,
            state: PhotoEditState(
                filter: filter
            )
        )

        let pixels = try pixelRGBA(
            from: result
        )

        let red = Int(pixels[0])

        let green = Int(pixels[1])

        let blue = Int(pixels[2])

        #expect(abs(red - green) <= 3)

        #expect(abs(green - blue) <= 3)

        #expect(abs(red - blue) <= 3)
        
    }
    
    @Test("Sepia produces warm color tones")
    func sepiaFilter() async throws {

        let original = makeImage(
            color: UIColor(
                white: 0.5,
                alpha: 1
            )
        )

        let engine = PhotoEditingEngine()

        let result = try await engine.render(
            image: original,
            state: PhotoEditState(
                filter: .sepia
            )
        )

        let pixels = try pixelRGBA(
            from: result
        )

        #expect(pixels[0] > pixels[2])

        #expect(pixels[0] > pixels[1])

        #expect(pixels[1] > pixels[2])
        
    }
    
    @Test("Vivid increases color separation")
    func vividFilter() async throws {

        let original = makeImage(
            color: UIColor(
                red: 0.6,
                green: 0.4,
                blue: 0.3,
                alpha: 1
            )
        )

        let engine = PhotoEditingEngine()

        let result = try await engine.render(
            image: original,
            state: PhotoEditState(
                filter: .vivid
            )
        )

        let originalPixels = try pixelRGBA(
            from: original
        )

        let editedPixels = try pixelRGBA(
            from: result
        )

        let originalRGB = originalPixels
            .prefix(3)
            .map { Int($0) }

        let editedRGB = editedPixels
            .prefix(3)
            .map { Int($0) }

        let originalDifference =
            (originalRGB.max() ?? 0)
            - (originalRGB.min() ?? 0)

        let editedDifference =
            (editedRGB.max() ?? 0)
            - (editedRGB.min() ?? 0)

        #expect(
            editedDifference > originalDifference
        )
        
    }
    
    @Test("Cool and warm produce different color temperatures")
    func temperatureFilters() async throws {

        let original = makeImage(
            color: UIColor(
                white: 0.5,
                alpha: 1
            )
        )

        let engine = PhotoEditingEngine()

        let coolImage = try await engine.render(
            image: original,
            state: PhotoEditState(
                filter: .cool
            )
        )

        let warmImage = try await engine.render(
            image: original,
            state: PhotoEditState(
                filter: .warm
            )
        )

        let coolPixels = try pixelRGBA(
            from: coolImage
        )

        let warmPixels = try pixelRGBA(
            from: warmImage
        )

        let coolTemperature =
            Int(coolPixels[2])
            - Int(coolPixels[0])

        let warmTemperature =
            Int(warmPixels[2])
            - Int(warmPixels[0])

        #expect(coolPixels != warmPixels)

        #expect(
            coolTemperature > warmTemperature
        )
        
    }
    
    @Test("Adjustment and filter are applied together")
    func combinedEditing() async throws {

        let original = makeImage(
            color: UIColor(
                white: 0.4,
                alpha: 1
            )
        )

        let engine = PhotoEditingEngine()

        let filterOnlyState = PhotoEditState(
            filter: .sepia
        )

        let combinedState = PhotoEditState(
            adjustment: PhotoAdjustment(
                brightness: 0.2
            ),
            filter: .sepia
        )

        let filterOnlyImage = try await engine.render(
            image: original,
            state: filterOnlyState
        )

        let combinedImage = try await engine.render(
            image: original,
            state: combinedState
        )

        let filterOnlyPixels = try pixelRGBA(
            from: filterOnlyImage
        )

        let combinedPixels = try pixelRGBA(
            from: combinedImage
        )

        #expect(
            combinedPixels[0] > filterOnlyPixels[0]
        )

        #expect(
            combinedPixels[1] > filterOnlyPixels[1]
        )

        #expect(
            combinedPixels[2] > filterOnlyPixels[2]
        )

        #expect(
            combinedPixels[0] > combinedPixels[2]
        )
        
    }
    
    @Test("Legacy adjustment API matches edit state API")
    func legacyRenderingCompatibility() async throws {

        let original = makeImage()

        let engine: any PhotoEditing =
            PhotoEditingEngine()

        let adjustment = PhotoAdjustment(
            brightness: 0.2,
            contrast: 1.2,
            saturation: 0.8
        )

        let legacyResult = try await engine.render(
            image: original,
            adjustment: adjustment
        )

        let stateResult = try await engine.render(
            image: original,
            state: PhotoEditState(
                adjustment: adjustment
            )
        )

        let legacyPixels = try pixelRGBA(
            from: legacyResult
        )

        let statePixels = try pixelRGBA(
            from: stateResult
        )

        #expect(legacyPixels == statePixels)
        
    }
    
    @Test("Filter rendering preserves original image")
    func preservesOriginalImage() async throws {

        let original = makeImage(
            color: .red
        )

        let originalPixels = try pixelRGBA(
            from: original
        )

        let engine = PhotoEditingEngine()

        let result = try await engine.render(
            image: original,
            state: PhotoEditState(
                adjustment: PhotoAdjustment(
                    brightness: 0.2
                ),
                filter: .sepia
            )
        )

        let afterPixels = try pixelRGBA(
            from: original
        )

        #expect(originalPixels == afterPixels)

        #expect(result !== original)
        
    }

}
