//
//  PhotoEditingError.swift
//  FrameEditor
//
//  Created by 이머영 on 12/10/26.
//

import Foundation

enum PhotoEditingError: LocalizedError {
    
    case invalidInputImage
    
    case filterOutputUnavailable
    
    case invalidImageExtent
    
    case renderingFailed
    
    /// Enum의 Associated Value를 활용해서 어떤 필터를 적용하다가 실패했는지 함께 전달하도록 설계했다
    /// Core 모델에서는 Presentation Extension의 title 대신 rawValue를 사용해서 UI 계층에 의존하지 않도록 한다
    case presetOutputUnavailable(PhotoFilter)
    
    var errorDescription: String? {
        
        switch self {
            
        case .invalidInputImage:
            return "Unable to prepare the original image."
            
        case .filterOutputUnavailable:
            return "Unable to apply the image filter."
            
        case .invalidImageExtent:
            return "The image has an invalid rendering area."
            
        case .renderingFailed:
            return "Unable to render the edited image."
            
        case .presetOutputUnavailable(let filter):
            return "Unable to apply the \(filter.rawValue) filter."
            
        }
        
    }
    
}
