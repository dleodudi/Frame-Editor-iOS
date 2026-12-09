//
//  PhotoAdjustment.swift
//  FrameEditor
//
//  Created by 이머영 on 12/8/26.
//

import Foundation

/// PhotoAdjustment는 객체의 고유한 정체성보다는 현재 편집 설정값 자체가 중요하다
/// 따라서 Value Type인 Struct가 적합하다
/// 이러한 값 의미론(Value Semantics)은 앞으로 Undo / Redo를 구현할 때 매우 유용하다
///
/// Equatable:
///     두 편집 설정이 동일한지 비교할 수 있도록 하는 Protocol
///     현재 모든 저장 프로퍼티가 Equatable을 준수하는 Float이므로 Swift 컴파일러가 == 구현을 자동으로 합성해준다
///     But Float의 동등성 비교는 정확한 값 비교이므로, 계산 결과에 미세한 오차가 발생하는 경우까지 동일하게 처리하지는 않는다
///
/// Codable:
///     Codable = Encodable + Decodable Protocol
///     편집 설정을 JSON으로 변환하고 다시 복원할 수 있다
///
/// Sendable:
///     Swift Concurrency에서 서로 다른 격리 영역 사이에 안전하게 전달할 수 있는 타입임을 나타내는 Protocol
///     현재 PhotoAdjustment는 Float 프로퍼티만 가지는 값 타입이므로 Sendable을 준수하기 적합하다
///     다만 Sendable을 선언한다고 해서 자동으로 백그라운드에서 실행되거나 모든 동시 접근 문제가 해경되는 것은 아니다
struct PhotoAdjustment: Codable, Equatable, Sendable {
    
    // MARK: - Properties
    
    private(set) var brightness: Float
    
    private(set) var contrast: Float
    
    private(set) var saturation: Float
    
    // MARK: - Initializer
    
    init(
        brightness: Float = PhotoAdjustmentType.brightness.defaultValue,
        contrast: Float = PhotoAdjustmentType.contrast.defaultValue,
        saturation: Float = PhotoAdjustmentType.saturation.defaultValue
    ) {
        self.brightness = PhotoAdjustmentType.brightness.clampedValue(brightness)
        self.contrast = PhotoAdjustmentType.contrast.clampedValue(contrast)
        self.saturation = PhotoAdjustmentType.saturation.clampedValue(saturation)
    }
    
    // MARK: - Default State
    
    /// 이미지 처리에서 Identity는 입력에 실질적인 변화를 주지 않는 상태를 의미한다
    /// 모든 편집 속성이 기본값인지 확인하는 계산 프로퍼티다
    /// 편집 효과가 없다면 불필요한 Core Image 렌더링을 생략할 수 있다
    static let identity = PhotoAdjustment()
    
    var isIdentity: Bool {
        self == Self.identity
    }
    
    // MARK: - Read Value
    
    func value(for type: PhotoAdjustmentType) -> Float {
        
        switch type {
            
        case .brightness:
            return brightness
            
        case .contrast:
            return contrast
            
        case .saturation:
            return saturation
            
        }
        
    }
    
    // MARK: - Update Value
    
    /// mutating: Struct 내부에서 자신의 저장 프로퍼티를 변경하려면 mutating 키워드가 필요하다
    /// Class에서는 인스턴스의 프로퍼티를 변경하기 위해 mutating을 사용하지 않지만, Struct는 값타입이므로 이러한 변경 가능성을 명시해야 한다
    mutating func setValue(
        _ value: Float,
        for type: PhotoAdjustmentType
    ) {
        
        let clampedValue = type.clampedValue(value)
        
        switch type {
            
        case .brightness:
            brightness = clampedValue
            
        case .contrast:
            contrast = clampedValue
            
        case .saturation:
            saturation = clampedValue
            
        }
        
    }
    
    // MARK: - Reset
    
    mutating func reset(_ type: PhotoAdjustmentType) {
        
        setValue(
            type.defaultValue,
            for: type
        )
        
    }
    
    mutating func resetAll() {
        
        self = Self.identity
        
    }
    
    // MARK: - Decodable
    
    /// 위의 코드에서는 Swift가 init(from:)을 자동으로 해준다
    /// 하지만 자동으로 합성된 Decodable 초기화는 작성한 일반 생성자를 거치지 않기 떄문에 clampedValue()가 적용되지 않을 수 있다
    /// ex) 다음 JSON을 복원하면 문제가 발생할 수 있다
    /// 이를 방지하기 위해 추가한다
    /// encode(to:)는 현재 프로퍼티와 CodingKeys를 기반으로 자동 합성할 수 있으므로 별도로 구현하지 않아도 된다
    private enum CodingKeys: String, CodingKey {
        
        case brightness
        case contrast
        case saturation
        
    }
    
    init(from decoder: Decoder) throws {
        
        let container = try decoder.container(
            keyedBy: CodingKeys.self
        )
        
        /// decodeIfPresent()를 사용한 이유는 저장된 JSON에 특정 편집 속성이 없거나 null일 때 기본값을 사용하기 위함
        /// 향후 새로운 편집 속성을 추가했을 때 기존 프로젝트와의 호환성을 유지하는 데 도움이 된다
        /// 단, 잘못된 데이터 타입까지 무시하는 것은 아니며 그런 경우에는 디코딩 오류가 발생한다
        let brightness = try container.decodeIfPresent(
            Float.self,
            forKey: .brightness
        ) ?? PhotoAdjustmentType.brightness.defaultValue
        
        let contrast = try container.decodeIfPresent(
            Float.self,
            forKey: .contrast
        ) ?? PhotoAdjustmentType.contrast.defaultValue
        
        let saturation = try container.decodeIfPresent(
            Float.self,
            forKey: .saturation
        ) ?? PhotoAdjustmentType.saturation.defaultValue
        
        self.init(
            brightness: brightness,
            contrast: contrast,
            saturation: saturation
        )
        
    }
    
}
