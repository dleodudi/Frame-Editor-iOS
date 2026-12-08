//
//  PhotoImageLoading.swift
//  FrameEditor
//
//  Created by 이머영 on 12/8/26.
//

import Foundation
import UIKit

@MainActor
protocol PhotoImageLoading {
    
    func loadImage(
        /// any는 해당 Protocol을 준수하는 구체적인 타입의 값을 담을 수 있는 Existential Type을 명시하는 키워드다
        /// [any] vs [some] vs [Generic]
        ///     - any Protocol: 서로 다른 구현 타입을 담을 수 있음
        ///     - some Protocol: 구체적인 타입을 숨기지만 타입의 정체성은 유지
        ///     - T: Protocol: Generic을 통한 타입 관계 유지
        /// 이번에는 viewModel의 타입을 변경하지 않고 실제 로더와 Mock 로더를 교체할 수 있도록 any를 선택
        from source: any PhotoImageSource
    ) async throws -> UIImage
    
}
