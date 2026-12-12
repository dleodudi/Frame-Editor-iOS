//
//  PhotoFilter.swift
//  FrameEditor
//
//  Created by 이머영 on 12/12/26.
//

import Foundation

/// 제공하는 필터는 미리 정의된 선택지 중 하나를 선택하는 방식이다
/// 따라서 String으로 직접 관리하는 것보다 Enum으로 관리하는 것이 안전하다
/// CaseIterable: 전체 필터 목록 조회
/// Identifiable: SwiftUI ForEach 사용
/// Codable: 프로젝트 편집 상태 저장 및 복원
/// Hashable: 필터 비교 및 썸네일 캐시 키 활용
/// Sendable: Actor 간 안전한 값 전달
///
/// PhotoFilter 역시 ViewModel의 MainActor와 PhotoEditingEngine의 Actor 사이에서 공유되는 모델이다
/// 따라서 Swift 6.2의 Default Actor Isolation 설정을 고려하여 처음부터 nonisolated를 명시했다
/// PhotoFilter는 변경 가능한 공유 상태를 가지지 않는 값 타입이므로 특정 Global Actor에 격리할 필요가 없다
/// Sendable vs nonisolated
///     - Sendable: 동시성 격리 영역 사이에서 값을 안전하게 전달할 수 있는지에 관한 개념
///     - nonisolated: 특정 Actor에 격리되지 않도록 지정하는 개념
nonisolated enum PhotoFilter: String, CaseIterable, Identifiable, Codable, Hashable, Sendable {
    
    case original
    case mono
    case sepia
    case vivid
    case cool
    case warm
    case noir
    case fade
    
    var id: String {
        rawValue
    }
    
    /// 기존 PhotoAdjustment에서 사용했던 Identity 개념을 필터에도 적용하는 것이다
    /// Original이 선택되어 있다면 필터 효과를 적용할 필요가 없기 때문이다
    var isIdentity: Bool {
        self == .original
    }
    
}
