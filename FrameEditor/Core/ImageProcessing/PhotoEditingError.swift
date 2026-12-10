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
            
        }
        
    }
    
}
