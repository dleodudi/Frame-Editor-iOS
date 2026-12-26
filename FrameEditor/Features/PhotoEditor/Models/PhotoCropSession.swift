//
//  PhotoCropSession.swift
//  FrameEditor
//
//  Created by 이머영 on 12/27/26.
//

import Foundation
import CoreGraphics

/// Crop 편집 중에만 존재하는 임시 편집 상태
///
/// Codable 을 채택하지 않은 이유
/// - 기존 PhotoEditState 와 PhotoTransform 은 Codable을 채택하고 있다.
/// - 나중에 프로젝트 저장이나 Non-destructive Editing을 구현할 때 편집 정보를 저장하기 위해서다
/// - 하지만 PhotoCropSession 은 편집 중에만 존재하는 임시 상태이므로 저장할 필요가 없다
nonisolated struct PhotoCropSession: Equatable, Sendable {
    
    // MARK: - Crop 편집 중에만 존재하는 임시 편집 상태
    
    /// Crop 편집을 시작했을 때의 적용된 영역
    let initialCropRect: PhotoCropRect
    
    /// 현재 편집 중인 Crop 영역
    private(set) var draftCropRect: PhotoCropRect
    
    /// 현재 선택한 Crop 비율
    private(set) var selectedAspectRatio: PhotoCropAspectRatio
    
    // MARK: - Initializer
    
    init(
        cropRect: PhotoCropRect = .identity
    ) {
        self.initialCropRect = cropRect
        
        self.draftCropRect = cropRect
        
        self.selectedAspectRatio = .free
    }
    
}

// MARK: - Computed Properties

extension PhotoCropSession {
    
    /// 실제 Crop 영역이 변경되었는지 확인
    /// Aspect Ratio만 변경하고 실제 Crop 영역은 동일하다면 false를 반환한다
    var hasChanges: Bool {
        draftCropRect != initialCropRect
    }
    
    /// 초기화할 수 있는 편집 상태인지 확인
    /// Crop 영역이 전체 이미지가 아니거나 고정 비율이 선택된 경우 Reset을 활성화한다
    var canReset: Bool {
        !draftCropRect.isIdentity || selectedAspectRatio != .free
    }
    
    /// 실제 이미지에 반영할 변경 사항이 있는지 확인
    /// 이전 Preview에서는 Aspect Ratio만 변경해도 Apply가 활성화됐지만, 실제 구현에서는 이미지에 영향을 주는 변경 사항만 기준으로 판단
    var canApply: Bool {
        hasChanges
    }
    
}

// MARK: - Crop Rect Management

extension PhotoCropSession {
    
    /// Gesture를 통해 변경된 Crop 영역을 반영한다
    /// 이 메서드는 기존 Crop Overlay의 Gesture 계산 결과를 전달받기 위한 메서드다
    /// 이미 PhotoCropInteraction에서 이미지 경계, 최소 크기, 고정 비율을 계산하기 떄문에 Session에서 동일한 계산을 반복하지 않는다
    /// 단, 고정 비율을 만족하는 Crop Rect를 전달한다는 것이 이 메서드의 전제 조건이다
    /// 다음 단계에서 Overlay와 연결할 떄 이를 유지해야 한다
    mutating func updateCropRect(
        _ cropRect: PhotoCropRect
    ) {
        
        guard draftCropRect != cropRect else {
            return
        }
        
        draftCropRect = cropRect
    
    }
    
}

// MARK: - Aspect Ratio Management

extension PhotoCropSession {
    
    /// 새로운 Crop 비율을 선택하고 현재 Draft 영역을 해당 비율에 맞게 조정한다
    mutating func selectAspectRatio(
        _ aspectRatio: PhotoCropAspectRatio,
        in imageSize: CGSize
    ) {
        
        guard selectedAspectRatio != aspectRatio else {
            return
        }
        
        guard imageSize.width.isFinite,
              imageSize.height.isFinite,
              imageSize.width > 0,
              imageSize.height > 0
        else {
            return
        }
        
        /// 새로운 계산 로직을 작성하지 않고 기존 모델의 책임을 유지하는 구조
        let updatedCropRect = PhotoCropAspectRatioCalculator.apply(
            aspectRatio,
            to: draftCropRect,
            in: imageSize
        )
        
        draftCropRect = updatedCropRect
        
        selectedAspectRatio = aspectRatio
        
    }
    
}

// MARK: - Reset

extension PhotoCropSession {

    /// 현재 편집 중인 Crop 영역을 전체 이미지로 복원한다
    /// reset 은 initialCropRect를 변경하지 않는다
    /// ex) 이전 crop을 적용한 상태에서 다시 crop 편집을 시작하고 reset을 눌렀다고 가정
    ///     reset 이후 cancel을 누르면 기존 crop이 유지되어야 하고, reset 이후 apply를 누르면 기존 crop이 제거되어야 한다
    ///     이것이 Draft State를 분리하는 가장 중요한 이유다
    mutating func reset() {

        draftCropRect = .identity

        selectedAspectRatio = .free
        
    }
    
}
