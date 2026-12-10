//
//  PhotoAdjustmentType+Presentation.swift
//  FrameEditor
//
//  Created by 이머영 on 12/10/26.
//

import Foundation

/// 기존 PhotoAdjustmentType은 Core 영역에 위치하고 이 모델은 이미지 처리에 필요한 속성과 유효성 검증을 담당한다
/// 반면 title과 iconName은 UI에서 어떻게 표시할 것인지에 대한 정보이기 때문에 이곳으로 분리했다
extension PhotoAdjustmentType {
    
    var title: String {
        
        switch self {
            
        case .brightness:
            return "Brightness"
            
        case .contrast:
            return "Contrast"
            
        case .saturation:
            return "Saturation"
            
        }
        
    }
    
    var iconName: String {
        
        switch self {
            
        case .brightness:
            return "sun.max"
            
        case .contrast:
            return "circle.lefthalf.filled"
            
        case .saturation:
            return "drop"
            
        }
        
    }
    
}
