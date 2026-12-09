//
//  PhotoAdjustmentType.swift
//  FrameEditor
//
//  Created by 이머영 on 12/8/26.
//

import Foundation

/// 먼저 편집 속성의 종류와 기본값, 허용 범위를 관리하는 Enum
enum PhotoAdjustmentType: String, CaseIterable, Identifiable {
    
    case brightness
    case contrast
    case saturation
    
    var id: String {
        rawValue
    }
    
    // MARK: - Default Value
    
    var defaultValue: Float {
        
        switch self {
            
        case .brightness:
            return 0.0
            
        case .contrast:
            return 1.0
            
        case .saturation:
            return 1.0
            
        }
        
    }
    
    // MARK: - Value Range
    
    /// Swift의 닫힌 범위를 나타내는 타입
    /// SwiftUI의 Slider를 구현할 때도 활용할 수 있다
    /// 이렇게 하면 Slider마다 범위를 하드코딩할 필요가 없다
    var range: ClosedRange<Float> {
        
        switch self {
            
        case .brightness:
            return -1.0...1.0
            
        case .contrast:
            return 0.5...2.0
            
        case .saturation:
            return 0.0...2.0
            
        }
        
    }
    
    // MARK: - Value Validation
    
    /// Clamping은 특정 값이 허용 범위를 벗어나지 않도록 제한한느 처리 방식
    /// UI에서 Slider 범위를 제한하더라도 프로젝트 복원이나 외부 데이터 등을 통해 잘못된 값이 전달될 수 있다
    /// 그래서 모델 자체에도 유효한 값을 유지하도록 설계해야 한다
    func clampedValue(_ value: Float) -> Float {
        
        /// Float에는 일반적인 숫자 외에 특수한 값이 존재한다
        ///     - .nan: 숫자로 표현할 수 없는 값
        ///     - .infinity: 양의 무한대
        ///     - -.infinity: 음의 무한대
        /// 이러한 값이 Core Image에 전달되지 않도록 기본 값으로 복원하는 방어코드 추가
        guard value.isFinite else {
            return defaultValue
        }
        
        return min(
            max(value, range.lowerBound),
            range.upperBound
        )
        
    }
    
}
