//
//  PhotoEditingEngine.swift
//  FrameEditor
//
//  Created by 이머영 on 12/10/26.
//

import Foundation
import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins

/// 기존 PhotoEditorViewModel은 Class로 구현했지만 PhotoEditingEngine은 actor로 구현했다
/// 두 객체의 역할과 실행 영역이 다르기 때문이다
/// 이미지 편집 엔진을 Actor로 구현하면 해당 Actor로 구현하면 해당 Actor에 격리된 작업을 직렬화할 수 있고, MainActor에서 이미지 렌더링을 직접 수행하지 않도록 분리할 수 있다
/// 다만 Actor는 전용 백그라운드 스레드를 생성한다는 의미는 아니다
/// Swift Concurrency의 Executor를 통해 작업이 실행된다
///     비교                         PhotoEditorViewModel          PhotoEditingEngine
///     타입                         Class                                         Actor
///     격리 영역                  MainActor                                자체 Actor
///     주요 책임                  내 상태 관리                                이미지 처리
///     Observation          사용                                            사용하지 않음
///     CIContext              보유하지 않음                              보유 및 재사용
/// CICOntext 자체는 여러 스레드에서 사용할 수 있는 타입이므로 반드시 Actor로 감싸야 하는 것은 아니다
/// 이번에는 향후 렌더링 상태와 캐시 관리까지 확장할 것을 고려하여 Actor를 선택했다
actor PhotoEditingEngine: PhotoEditing {
    
    // MARK: - Properties
    
    private let context: CIContext
    
    // MARK: - Initializer
    
    /// PhotoEditorEngine이 생성될 때 CIContext도 한 번 생성된다
    /// 이후 render()를 여러 번 호출하더라도 동일한 Context를 사용하게 된다
    /// CIContext는 렌더링에 필요한 내부 리소스, 캐시, 컴파일된 커널 등을 관리할 수 있다
    /// 따라서 앞으로 Slider를 움직일 때마다 새로운 CIContext를 생성하는 방식은 피할 것이다
    /// 반대로 CIFilter는 변경 가능한 객체이므로 현재처럼 렌더링마다 지역 변수로 생성하는 방식으로 시작한다
    init() {
        self.context = CIContext()
    }
    
    // MARK: - Rendering
    
    func render(
        image: UIImage,
        state: PhotoEditState
    ) async throws -> UIImage {
        
        try Task.checkCancellation()
        
        // 1. Identity 최적화
        
        guard !state.isIdentity else {
            
            return image
        }
        
        // 2. 원본 이미지 준비
        
        /// UIImage는 내부적으로 CGImage 또는 CIImage를 기반으로 생성될 수 있다
        /// image.cgImage 만 확인하는 방식으로 구현하면 CIImage를 기반으로 생성된 UIImage를 처리하지 못할 수 있다
        let inputImage = try makeInputImage(
            from: image
        )
        
        try Task.checkCancellation()
        
        // 3. Adjustment 적용
        
        let adjustedImage = try applyAdjustments(
            to: inputImage,
            adjustment: state.adjustment
        )
        
        try Task.checkCancellation()
        
        // 4. Filter 적용
        
        let filteredImage = try applyFilter(
            to: adjustedImage,
            filter: state.filter
        )
        
        try Task.checkCancellation()
        
        // 5. 회전 및 반전 적용
        
        let transformedImage = try PhotoGeometryProcessor.apply(
            to: filteredImage,
            transform: state.transform
        )
        
        try Task.checkCancellation()
        
        // 5. 최종 이미지 렌더링
        
        let renderedImage = try makeRenderedImage(
            from: transformedImage,
            scale: image.scale
        )
        
        try Task.checkCancellation()
        
        return renderedImage
        
    }
    
}

// MARK: - Input Image

private extension PhotoEditingEngine {
    
    func makeInputImage(
        from image: UIImage
    ) throws -> CIImage {
        
        let inputImage: CIImage
        
        if let ciImage = image.ciImage {
            
            inputImage = ciImage
            
        } else if let cgImage = image.cgImage {
            
            inputImage = CIImage(
                cgImage: cgImage
            )
            
        } else {
            
            throw PhotoEditingError.invalidInputImage
            
        }
        
        return inputImage.oriented(
            image.cgImageOrientation
        )
        
    }
    
}

// MARK: - Image Adjustments

private extension PhotoEditingEngine {
    
    func applyAdjustments(
        to image: CIImage,
        adjustment: PhotoAdjustment
    ) throws -> CIImage {
        
        guard !adjustment.isIdentity else {
            return image
        }
        
        let filter = CIFilter.colorControls()
        
        filter.inputImage = image
        
        filter.brightness = adjustment.brightness
        
        filter.contrast = adjustment.contrast
        
        filter.saturation = adjustment.saturation
        
        guard let outputImage = filter.outputImage else {
            
            throw PhotoEditingError.filterOutputUnavailable
            
        }
        
        return outputImage
        
    }
    
}

// MARK: - Image Rendering

private extension PhotoEditingEngine {
    
    func makeRenderedImage(
        from image: CIImage,
        scale: CGFloat
    ) throws -> UIImage {
        
        let extent = image.extent
        
        guard !extent.isEmpty,
              !extent.isInfinite,
              !extent.isNull,
              extent.origin.x.isFinite,
              extent.origin.y.isFinite,
              extent.width.isFinite,
              extent.height.isFinite else {
            
            throw PhotoEditingError.invalidImageExtent
            
        }
        
        guard let cgImage = context.createCGImage(
            image,
            from: extent
        ) else {
            
            throw PhotoEditingError.renderingFailed
            
        }
        
        return UIImage(
            cgImage: cgImage,
            scale: scale,
            orientation: .up
        )
        
    }
    
}

// MARK: - Photo Filter

private extension PhotoEditingEngine {
    
    func applyFilter(
        to image: CIImage,
        filter: PhotoFilter
    ) throws -> CIImage {
        
        switch filter {
            
        case .original:
            return image
            
        case .mono:
            return try applyMono(to: image)
            
        case .sepia:
            return try applySepia(to: image)
            
        case .vivid:
            return try applyVivid(to: image)
            
        case .cool:
            return try applyTemperature(
                to: image,
                targetTemperature: 7500,
                preset: .cool
            )
            
        case .warm:
            return try applyTemperature(
                to: image,
                targetTemperature: 4500,
                preset: .warm
            )
            
        case .noir:
            return try applyNoir(to: image)
            
        case .fade:
            return try applyFade(to: image)
            
        }
        
    }
    
    func applyMono(
        to image: CIImage
    ) throws -> CIImage {
        
        let filter = CIFilter.photoEffectMono()
        
        filter.inputImage = image
        
        guard let outputImage = filter.outputImage else {
            
            throw PhotoEditingError.presetOutputUnavailable(.mono)
            
        }
        
        return outputImage
        
    }
    
    func applySepia(
        to image: CIImage
    ) throws -> CIImage {
        
        let filter = CIFilter.sepiaTone()
        
        filter.inputImage = image
        
        filter.intensity = 0.85
        
        guard let outputImage = filter.outputImage else {
            throw PhotoEditingError.presetOutputUnavailable(.sepia)
        }
        
        return outputImage
        
    }
    
    func applyVivid(
        to image: CIImage
    ) throws -> CIImage {

        let filter = CIFilter.colorControls()

        filter.inputImage = image

        filter.brightness = 0.0

        filter.contrast = 1.15

        filter.saturation = 1.4

        guard let outputImage = filter.outputImage else {

            throw PhotoEditingError
                .presetOutputUnavailable(.vivid)
        }

        return outputImage
        
    }
    
    func applyTemperature(
        to image: CIImage,
        targetTemperature: CGFloat,
        preset: PhotoFilter
    ) throws -> CIImage {

        let filter = CIFilter.temperatureAndTint()

        filter.inputImage = image

        filter.neutral = CIVector(
            x: 6500,
            y: 0
        )

        filter.targetNeutral = CIVector(
            x: targetTemperature,
            y: 0
        )

        guard let outputImage = filter.outputImage else {

            throw PhotoEditingError
                .presetOutputUnavailable(preset)
        }

        return outputImage
        
    }
    
    func applyNoir(
        to image: CIImage
    ) throws -> CIImage {

        let filter = CIFilter.photoEffectNoir()

        filter.inputImage = image

        guard let outputImage = filter.outputImage else {

            throw PhotoEditingError
                .presetOutputUnavailable(.noir)
        }

        return outputImage
        
    }
    
    func applyFade(
        to image: CIImage
    ) throws -> CIImage {

        let filter = CIFilter.photoEffectFade()

        filter.inputImage = image

        guard let outputImage = filter.outputImage else {

            throw PhotoEditingError
                .presetOutputUnavailable(.fade)
        }

        return outputImage
        
    }
    
}
