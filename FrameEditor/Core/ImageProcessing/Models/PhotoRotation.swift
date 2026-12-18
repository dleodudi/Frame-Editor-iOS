//
//  PhotoRotation.swift
//  FrameEditor
//
//  Created by 이머영 on 12/18/26.
//

import Foundation

/// Enum을 사용하면 항상 네가지 상태 중 하나만 유지할 수 있어 관리가 간단해진다
nonisolated enum PhotoRotation: Int, CaseIterable, Codable, Equatable, Sendable {
    
    case zero = 0
    case ninety = 90
    case oneEighty = 180
    case twoSeventy = 270
    
    var degrees: Double {
        
        Double(rawValue)
        
    }
    
    var radians: Double {
        
        degrees * .pi / 180
        
    }
    
    var isIdentity: Bool {
        
        self == .zero
        
    }
    
    var clockwise: PhotoRotation {
        
        switch self {
            
        case .zero:
            return .ninety
            
        case .ninety:
            return .oneEighty
            
        case .oneEighty:
            return .twoSeventy
            
        case .twoSeventy:
            return .zero
            
        }
        
    }
    
    var counterClockwise: PhotoRotation {
        
        switch self {
            
        case .zero:
            return .twoSeventy
            
        case .ninety:
            return .zero
            
        case .oneEighty:
            return .ninety
            
        case .twoSeventy:
            return .oneEighty
            
        }
        
    }
    
}
