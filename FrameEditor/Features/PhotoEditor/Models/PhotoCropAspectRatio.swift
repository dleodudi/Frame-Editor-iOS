//
//  PhotoCropAspectRatio.swift
//  FrameEditor
//
//  Created by 이머영 on 12/21/26.
//

import Foundation
import CoreGraphics

/// 사진 Crop 영역에 적용할 종횡비 옵션
/// - CaseIterable : 전체 비율 옵션을 UI에 표시
/// - Identifiable : Swift UI ForEach에서 사용
/// - Equatable : 현재 선택된 비율 비교
/// - Sendable : Concurrency 환경에서 안전하게 전달
nonisolated enum PhotoCropAspectRatio: String, CaseIterable, Identifiable, Equatable, Sendable {
    
    case free
    case original
    case square
    
    case fourThree
    case threeFour
    
    case sixteenNine
    case nineSixteen
    
    case threeTwo
    case twoThree
    
    var id: String {
        rawValue
    }
    
}

// MARK: - Presentation

extension PhotoCropAspectRatio {
    
    /// 사용자에게 표시할 비율 이름
    var title: String {
        
        switch self {
            
        case .free:
            return "Free"
            
        case .original:
            return "Original"
            
        case .square:
            return "1:1"
            
        case .fourThree:
            return "4:3"
            
        case .threeFour:
            return "3:4"
            
        case .sixteenNine:
            return "16:9"
            
        case .nineSixteen:
            return "9:16"
            
        case .threeTwo:
            return "3:2"
            
        case .twoThree:
            return "2:3"
            
        }
        
    }
    
}

// MARK: - Ratio

extension PhotoCropAspectRatio {
    
    /// 실제 이미지 영역을 기준으로 적용할 가로 / 세로 비율을 반환한다
    /// Free 모드는 비율 제한이 없으므로 nil을 반환한다
    func ratio(for imageSize: CGSize) -> CGFloat? {
        
        switch self {
                
        case .free:
            return nil
            
        /// Original을 별도로 처리하는 이유
        /// - Square 나 16:9는 항상 동일한 비율을 사용하지만 Original은 현재 이미지 크기에 따라 달라진다
        /// - Crop을 회전 및 반환 이후에 적용하기 때문에 Original 비율도 회전 및 반전이 적용된 Crop 이전 이미지의 비율을 기준으로 사용할 것이다
        /// - 미세 회전이 적용된 경우에는 확장된 이미지 경계의 비율을 사용하게 된다
        /// - 이는 현재 Geometry 파이프라인과 일관성을 유지하기 위해 선택한 정책이다
        case .original:
            
            guard imageSize.width > 0,
                  imageSize.height > 0,
                  imageSize.width.isFinite,
                  imageSize.height.isFinite
                    else {
                return nil
            }
            
            let ratio = imageSize.width / imageSize.height
            
            guard ratio.isFinite,
                  ratio > 0
                    else {
                return nil
            }
            
            return ratio
            
        case .square:
            return 1
            
        case .fourThree:
            return 4.0 / 3.0
            
        case .threeFour:
            return 3.0 / 4.0
            
        case .sixteenNine:
            return 16.0 / 9.0
            
        case .nineSixteen:
            return 9.0 / 16.0
            
        case .threeTwo:
            return 3.0 / 2.0
            
        case .twoThree:
            return 2.0 / 3.0
            
        }
        
    }
        
    /// 고정 비율 모드인지 여부
    var isFixed: Bool {
        self != .free
    }
    
}
