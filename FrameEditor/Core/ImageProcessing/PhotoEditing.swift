//
//  PhotoEditing.swift
//  FrameEditor
//
//  Created by 이머영 on 12/10/26.
//

import Foundation
import UIKit

/// PhotoImageLoader를 구현하면서 Dependency Injection을 적용한 것처럼 동일한 설계 방식 사용
/// 이렇게 하면 나중에 Core Image 기반 엔진을 Metal 기반 엔진으로 변경하더라도 ViewModel의 의존성 구조를 유지할 수 있다
nonisolated protocol PhotoEditing: Sendable {
    
    func render(
        image: UIImage,
        adjustment: PhotoAdjustment
    /// 이미지 렌더링은 처리할 이미지의 크기와 필터의 복잡도에 따라 상당한 시간이 걸릴 수 있다
    /// async는 비동기 호출을 지원하고, throws는 이미지 변환 및 렌더링 오류를 호출자에게 전달하기 위한 것이다
    /// 다만 async를 붙였다고 자동으로 백그라운드에서 실행되는 것은 아니다
    ) async throws -> UIImage
    
}
