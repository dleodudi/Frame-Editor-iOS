//
//  PhotoCanvasLayoutTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/28/26.
//

import Foundation
import CoreGraphics
import Testing

@testable import FrameEditor

@Suite("Photo Canvas Layout Tests")
struct PhotoCanvasLayoutTests {

    private let tolerance: CGFloat = 0.000001
    
    @Test("Landscape image fits inside portrait canvas")
    func landscapeImageAspectFit() {

        let rect = PhotoCanvasLayout.aspectFitRect(
            imageSize: CGSize(
                width: 400,
                height: 300
            ),
            in: CGSize(
                width: 300,
                height: 400
            )
        )

        #expect(abs(rect.width - 300) < tolerance)

        #expect(abs(rect.height - 225) < tolerance)

        #expect(abs(rect.minX) < tolerance)

        #expect(abs(rect.minY - 87.5) < tolerance)
    }
    
    @Test("Portrait image fits inside landscape canvas")
    func portraitImageAspectFit() {

        let rect = PhotoCanvasLayout.aspectFitRect(
            imageSize: CGSize(
                width: 300,
                height: 400
            ),
            in: CGSize(
                width: 400,
                height: 300
            )
        )

        #expect(abs(rect.width - 225) < tolerance)

        #expect(abs(rect.height - 300) < tolerance)

        #expect(abs(rect.minX - 87.5) < tolerance)

        #expect(abs(rect.minY) < tolerance)
    }
    
    @Test("Square image remains square")
    func squareImageAspectFit() {

        let rect = PhotoCanvasLayout.aspectFitRect(
            imageSize: CGSize(
                width: 400,
                height: 400
            ),
            in: CGSize(
                width: 300,
                height: 500
            )
        )

        #expect(abs(rect.width - 300) < tolerance)

        #expect(abs(rect.height - 300) < tolerance)

        #expect(abs(rect.minX) < tolerance)

        #expect(abs(rect.minY - 100) < tolerance)
    }
    
    @Test("Matching aspect ratios fill entire canvas")
    func matchingAspectRatio() {

        let canvasSize = CGSize(
            width: 200,
            height: 150
        )

        let rect = PhotoCanvasLayout.aspectFitRect(
            imageSize: CGSize(
                width: 400,
                height: 300
            ),
            in: canvasSize
        )

        #expect(rect.origin == .zero)

        #expect(rect.size == canvasSize)
    }
    
    @Test("Small image scales up to fit canvas")
    func smallImageUpscaling() {

        let rect = PhotoCanvasLayout.aspectFitRect(
            imageSize: CGSize(
                width: 100,
                height: 50
            ),
            in: CGSize(
                width: 400,
                height: 400
            )
        )

        #expect(abs(rect.width - 400) < tolerance)

        #expect(abs(rect.height - 200) < tolerance)

        #expect(abs(rect.minX) < tolerance)

        #expect(abs(rect.minY - 100) < tolerance)
    }
    
    @Test(
        "Aspect fit preserves image aspect ratio",
        arguments: [
            CGSize(width: 400, height: 300),
            CGSize(width: 300, height: 400),
            CGSize(width: 400, height: 400),
            CGSize(width: 1920, height: 1080),
            CGSize(width: 1080, height: 1920),
            CGSize(width: 6000, height: 1000),
            CGSize(width: 1000, height: 6000)
        ]
    )
    func preservesAspectRatio(
        imageSize: CGSize
    ) {

        let rect = PhotoCanvasLayout.aspectFitRect(
            imageSize: imageSize,
            in: CGSize(
                width: 320,
                height: 480
            )
        )

        let originalRatio =
            imageSize.width / imageSize.height

        let displayRatio =
            rect.width / rect.height

        #expect(
            abs(originalRatio - displayRatio)
                < tolerance
        )
    }
    
    @Test(
        "Aspect fit stays within canvas bounds",
        arguments: [
            CGSize(width: 400, height: 300),
            CGSize(width: 300, height: 400),
            CGSize(width: 400, height: 400),
            CGSize(width: 6000, height: 1000),
            CGSize(width: 1000, height: 6000)
        ]
    )
    func respectsCanvasBounds(
        imageSize: CGSize
    ) {

        let canvasSize = CGSize(
            width: 320,
            height: 480
        )

        let rect = PhotoCanvasLayout.aspectFitRect(
            imageSize: imageSize,
            in: canvasSize
        )

        #expect(!rect.isEmpty)

        #expect(rect.minX >= -tolerance)

        #expect(rect.minY >= -tolerance)

        #expect(
            rect.maxX <= canvasSize.width + tolerance
        )

        #expect(
            rect.maxY <= canvasSize.height + tolerance
        )
    }
    
    @Test(
        "Aspect fit centers image inside canvas",
        arguments: [
            CGSize(width: 400, height: 300),
            CGSize(width: 300, height: 400),
            CGSize(width: 400, height: 400),
            CGSize(width: 1920, height: 1080),
            CGSize(width: 1080, height: 1920)
        ]
    )
    func centersImage(
        imageSize: CGSize
    ) {

        let canvasSize = CGSize(
            width: 320,
            height: 480
        )

        let rect = PhotoCanvasLayout.aspectFitRect(
            imageSize: imageSize,
            in: canvasSize
        )

        #expect(
            abs(rect.midX - canvasSize.width / 2)
                < tolerance
        )

        #expect(
            abs(rect.midY - canvasSize.height / 2)
                < tolerance
        )
    }
    
    @Test(
        "Invalid image size returns zero rect",
        arguments: [
            CGSize.zero,
            CGSize(width: 0, height: 300),
            CGSize(width: 400, height: 0),
            CGSize(width: -400, height: 300),
            CGSize(width: 400, height: -300),
            CGSize(width: CGFloat.infinity, height: 300),
            CGSize(width: 400, height: CGFloat.nan)
        ]
    )
    func invalidImageSize(
        imageSize: CGSize
    ) {

        let rect = PhotoCanvasLayout.aspectFitRect(
            imageSize: imageSize,
            in: CGSize(
                width: 300,
                height: 400
            )
        )

        #expect(rect == .zero)
    }
    
    @Test(
        "Invalid canvas size returns zero rect",
        arguments: [
            CGSize.zero,
            CGSize(width: 0, height: 400),
            CGSize(width: 300, height: 0),
            CGSize(width: -300, height: 400),
            CGSize(width: 300, height: -400),
            CGSize(width: CGFloat.infinity, height: 400),
            CGSize(width: 300, height: CGFloat.nan)
        ]
    )
    func invalidCanvasSize(
        canvasSize: CGSize
    ) {

        let rect = PhotoCanvasLayout.aspectFitRect(
            imageSize: CGSize(
                width: 400,
                height: 300
            ),
            in: canvasSize
        )

        #expect(rect == .zero)
    }
    
}
