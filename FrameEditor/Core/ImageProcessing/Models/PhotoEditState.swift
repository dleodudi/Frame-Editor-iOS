//
//  PhotoEditState.swift
//  FrameEditor
//
//  Created by 이머영 on 12/12/26.
//

import Foundation

/// PhotoAdjustment는 밝기, 대비, 채도라는 특정 편집 기능만 담당하고 있다
/// PhotoEditState는 현재 사진에 적용된 전체 편집 상태를 의미한다
/// 이 모델 하나만 있으면 현재 사진에 어떤 편집 효과가 적용되어 있는지 알 수 있다
nonisolated struct PhotoEditState: Codable, Equatable, Sendable {
    
    private(set) var adjustment: PhotoAdjustment
    
    private(set) var filter: PhotoFilter
    
    private(set) var transform: PhotoTransform
    
    init(
        adjustment: PhotoAdjustment = .identity,
        filter: PhotoFilter = .original,
        transform: PhotoTransform = .identity
    ) {
        
        self.adjustment = adjustment
        
        self.filter = filter
        
        self.transform = transform
        
    }
    
    static let identity = PhotoEditState()
    
    var isIdentity: Bool {
        
        /// 기존에는 Adjustment만 확인하면 됐지만, 이제 밝기, 대비, 채도가 모두 기본값이더라도 필터가 적용되어 있다면 렌더링해야 한다
        /// 두 조건 모두 만족해야 원본 이미지 상태인 것이다
        adjustment.isIdentity
        && filter.isIdentity
        && transform.isIdentity
        
    }
    
    // MARK: - Adjustment
    
    mutating func updateAdjustment(
        _ value: Float,
        for type: PhotoAdjustmentType
    ) {
        
        adjustment.setValue(
            value,
            for: type
        )
        
    }
    
    /// Reset 기능을 분리한 이유
    ///     메서드                                     Adjustment              Filter
    ///     resetAdjustment()              특정 항목 초기화          유지
    ///     resetAllAdjustments()        전체 초기화                 유지
    ///     resetFilter()                         유지                            Original
    ///     resetAll()                              전체 초기화                 Original
    /// ex) Adjust 탭에서 Reset All을 눌렀다고 Sepia 필터까지 제거되면 사용자 입장에서는 의도하지 않은 동작일 수 있다
    /// 따라서 각 편집 기능의 초기화와 전체 편집 상태 초기화를 분리하는 것이다
    
    mutating func resetAdjustment(
        _ type: PhotoAdjustmentType
    ) {
        
        adjustment.reset(type)
        
    }
    
    mutating func resetAllAdjustments() {
        
        adjustment.resetAll()
        
    }
    
    // MARK: - Filter
    
    mutating func selectFilter(
        _ filter: PhotoFilter
    ) {
        
        self.filter = filter
        
    }
    
    mutating func resetFilter() {
        
        filter = .original
        
    }
    
    // MARK: - Reset
    
    mutating func resetAll() {
        
        self = .identity
        
    }
    
}

// MARK: - Transform

extension PhotoEditState {
    
    // MARK: - Rotation
    
    mutating func rotateClockwise() {
        
        transform.rotateClockwise()
        
    }
    
    mutating func rotateCounterClockwise() {
        
        transform.rotateCounterClockwise()
        
    }
    
    mutating func setStraightenAngle(_ angle: Double) {
        
        transform.setStraightenAngle(angle)
        
    }
    
    mutating func setCropRect(_ rect: PhotoCropRect) {
        
        transform.setCropRect(rect)
        
    }
    
    /// 사용자 기준 미세 회전 각도 변경
    mutating func setDisplayStraightenAngle(
        _ angle: Double
    ) {

        transform.setDisplayStraightenAngle(angle)
        
    }
    
    // MARK: - Reflection
    
    mutating func toggleHorizontalFlip() {
        
        transform.toggleHorizontalFlip()
        
    }
    
    mutating func toggleVerticalFlip() {
        
        transform.toggleVerticalFlip()
        
    }
    
    // MARK: - Reset
    
    mutating func resetStraighten() {
        
        transform.resetStraighten()
        
    }
    
    mutating func resetRotationAndFlip() {
        
        transform.resetRotation()
        transform.resetStraighten()
        transform.resetFlip()
        
    }
    
    mutating func resetRotation() {
        
        transform.resetRotation()
        
    }
    
    mutating func resetFlip() {
        
        transform.resetFlip()
        
    }
    
    mutating func resetCrop() {
        
        transform.resetCrop()
        
    }
    
    mutating func resetTransform() {
        
        transform.resetAll()
        
    }
    
}

// MARK: - Codable

extension PhotoEditState {

    private enum CodingKeys: String, CodingKey {

        case adjustment
        case filter
        case transform
        
    }

    init(from decoder: Decoder) throws {

        let container = try decoder.container(
            keyedBy: CodingKeys.self
        )

        self.init(
            
            adjustment: try container.decodeIfPresent(
                PhotoAdjustment.self,
                forKey: .adjustment
            ) ?? .identity,

            filter: try container.decodeIfPresent(
                PhotoFilter.self,
                forKey: .filter
            ) ?? .original,

            transform: try container.decodeIfPresent(
                PhotoTransform.self,
                forKey: .transform
            ) ?? .identity
            
        )
        
    }
    
}
