//
//  PhotoEditorTool.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import Foundation

/// CaseIterable은 enum에 정의된 모든 case를 순회할 수 있도록 해주는 프로토콜이다
/// 반환되는 값 : [.adjust, .filter, .crop, .rotate]
/// 따라서 각각의 버튼을 직접 작성하지 않고 ForEach를 활용할 수 있다
enum PhotoEditorTool: String, CaseIterable, Identifiable {
    
    case adjust
    case filters
    case crop
    case rotate
    
    var id: String {
        rawValue
    }
    
}

// MARK: - Presentation

extension PhotoEditorTool {
    
    var title: String {
        switch self {
        case .adjust:
            return "Adjust"
        case .filters:
            return "Filters"
        case .crop:
            return "Crop"
        case .rotate:
            return "Rotate"
        }
    }
    
    var iconName: String {
        switch self {
        case .adjust:
            return "slider.horizontal.3"
        case .filters:
            return "camera.filters"
        case .crop:
            return "crop"
        case .rotate:
            return "rotate.right"
        }
    }
    
}
