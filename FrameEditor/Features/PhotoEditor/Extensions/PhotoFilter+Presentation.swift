//
//  PhotoFilter+Presentation.swift
//  FrameEditor
//
//  Created by 이머영 on 12/12/26.
//

import Foundation

/// 왜 모델에 title을 직접 넣지 않는가?
/// PhotoFilter는 이미지 처리 엔진에서도 사용하는 Core 모델이다
/// 반면 title은 화면에 어떤 이름으로 표시할지 결정하는 Presentation 영역의 책임이다
/// 이렇게 책임을 분리하면 Core Image 엔진이나 프로젝트 저장 기능이 UI 표시 문자열에 의존하지 않게 된다
extension PhotoFilter {
    
    var title: String {
        
        switch self {
            
        case .original:
            return "Original"
            
        case .mono:
            return "Mono"
            
        case .sepia:
            return "Sepia"
            
        case .vivid:
            return "Vivid"
            
        case .cool:
            return "Cool"
            
        case .warm:
            return "Warm"
            
        case .noir:
            return "Noir"
            
        case .fade:
            return "Fade"
            
        }
        
    }
    
}
