//
//  PhotoImageLoadingError.swift
//  FrameEditor
//
//  Created by 이머영 on 12/6/26.
//

import Foundation

enum PhotoImageLoadingError: LocalizedError {
    
    case dataUnavailable
    
    case invalidImageData
    
    var errorDescription: String? {
        switch self {
        case .dataUnavailable:
            return "Unable to load photo data."
        case .invalidImageData:
            return "The selected file is not a valid image."
        }
    }
    
}
