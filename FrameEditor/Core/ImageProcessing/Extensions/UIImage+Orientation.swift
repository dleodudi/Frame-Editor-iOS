//
//  UIImage+Orientation.swift
//  FrameEditor
//
//  Created by 이머영 on 12/10/26.
//

import Foundation
import UIKit
import ImageIO

/// 아이폰을 세로로 들고 사진을 촬영하더라도 실제 이미지 파일 내부의 픽셀 데이터는 가로 방향으로 저장되어 있을 수 있다
/// UIImage는 imageOrientation 정보를 통해 화면에 올바른 방향으로 표시해준다
/// 하지만 CGImage의 픽셀 데이터를 직접 Core Image에 전달할 때는 해당 방향을 별도로 처리해야 한다
/// 방향 처리를 하지 않으면 다음과 같은 문제가 발생할 수 있다
///     - 편집 후 사진이 90도 회전됨
///     - 셀카 사진의 좌우 반전 상태가 달라짐
///     - Crop 좌표와 실제 이미지 좌표를 일치하지 않음
///     - Preview와 Export 결과의 방향이 달라짐
/// 따라서 편집 엔진에 이미지를 전달할 때 방향을 정규화 해야한다
extension UIImage {
    
    var cgImageOrientation: CGImagePropertyOrientation {
        
        switch imageOrientation {
            
        case .up:
            return .up
            
        case .down:
            return .down
            
        case .left:
            return .left
            
        case .right:
            return .right
            
        case .upMirrored:
            return .upMirrored
            
        case .downMirrored:
            return .downMirrored
            
        case .leftMirrored:
            return .leftMirrored
            
        case .rightMirrored:
            return .rightMirrored
            
        @unknown default:
            return .up
            
        }
        
    }
    
}
