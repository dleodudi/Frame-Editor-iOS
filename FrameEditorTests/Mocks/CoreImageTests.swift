//
//  CoreImageTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/8/26.
//

import Foundation
import Testing
import UIKit
import CoreImage
/// Core Image의 내장 필터를 타입 안전하게 사용할 수 있도록 제공하는 모듈
/// [기존 문자열 기반 방식]
///     let filter = CIFilter(
///         name: "CIColorControls"
///     )
///     filter?,setValue(
///         0.2,
///         forKey: "inputVirghtness"
///     )
/// [타입 안전한 방식]
///     let filter = CIFilter.colorControls()
///     filter.brightness = 0.2
import CoreImage.CIFilterBuiltins

@Suite("Core Image Tests")
@MainActor
struct CoreImageTests {
    
    @Test("Core Image color controls rendering")
    func colorControlsRendering() throws {
        
        // 1, 테스트용 UIImage 생성
        
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        
        let renderer = UIGraphicsImageRenderer(
            size: CGSize(width: 100, height: 100),
            format: format
        )
        
        let originalImage = renderer.image { context in
            
            UIColor(
                red: 0.4,
                green: 0.5,
                blue: 0.6,
                alpha: 1
            ).setFill()
            
            context.fill(
                CGRect(
                    x: 0,
                    y: 0,
                    width: 100,
                    height: 100
                )
            )
            
        }
        
        // 2. UIImage -> CIImage
        
        /// #require : Optional 값이 nil이 아닌지 검증하면서 안전하게 Unwrapping 할 수 있다
        /// 매크로                                     실패 시 동작
        /// #expect                                실패 기록 후 테스트 계속 진행 가능
        /// #require                                오류를 발생시켜 현재 테스트 흐름 중단 가능
        let inputImage = try #require(
            CIImage(image: originalImage)
        )
        
        // 3. CIFilter 생성
        
        let filter = CIFilter.colorControls()
        
        filter.inputImage = inputImage
        filter.brightness = 0.2
        filter.contrast = 1.2
        filter.saturation = 0.8
        
        // 4. Output CIImage
        
        let outputImage = try #require(
            filter.outputImage
        )
        
        // 5. CIContext 생성
        
        let context = CIContext()
        
        // 6. 실제 이미지 렌더링
        
        let cgImage = try #require(
            context.createCGImage(
                outputImage,
                from: outputImage.extent
            )
        )
        
        // 7. CGImage -> UIImage
        
        let editedImage = UIImage(cgImage: cgImage)
        
        // 8. 렌더링 결과 검증
        
        #expect(cgImage.width == 100)
        #expect(cgImage.height == 100)
        
        #expect(
            editedImage.size == originalImage.size
        )
        
        #expect(editedImage !== originalImage)
        
        print("""
        ===== Core Image Test =====
        Input Extent: \(inputImage.extent)
        Output Extent: \(outputImage.extent)
        Rendered Width: \(cgImage.width)
        Rendered Height: \(cgImage.height)
        ===========================
        """)
        
    }
    
    
}
