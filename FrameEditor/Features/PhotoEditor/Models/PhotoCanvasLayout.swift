//
//  PhotoCanvasLayout.swift
//  FrameEditor
//
//  Created by 이머영 on 12/28/26.
//

import Foundation
import CoreGraphics

/// Canvas 내부에서 이미지가 표시되는 영역을 계산한다
nonisolated enum PhotoCanvasLayout {
    
    /// 이미지 비율을 유지하면서 Canvas 내부에 표시할 CGRect를 계산한다
    /// 왜 CGRect를 반환하나?
    /// - 단순히 표시 크기만 필요하다면 CGSize를 반환해도 된다
    /// - 하지만 이후 Crop Overlay, Zoom, Pan, 좌표 변환 등을 구현할 때는 이미지가 Canvas 내부의 어느 위치에 존재하는지도 중요하다
    ///     타입              포함 정보
    ///     CGSize       width, height
    ///     CGPoint      x, y
    ///     CGRect       origin, size
    /// - 따라서 크기와 위치를 모두 포함하는 CGRect를 반환하도록 설계
    static func aspectFitRect(
        imageSize: CGSize,
        in canvasSize: CGSize
    ) -> CGRect {
        
        /// 1. 이미지 및 Canvas 크기 검증
        guard isValidSize(imageSize),
              isValidSize(canvasSize)
        else {
            return .zero
        }
        
        /// 2. 가로 및 세로 Scale 계산
        let scaleX = canvasSize.width / imageSize.width
        
        let scaleY = canvasSize.height / imageSize.height
        
        /// 3. 이미지 전체가 표시될 수 있는 Scale 계산
        let scale = min(scaleX, scaleY)
        
        guard scale.isFinite,
              scale > 0
        else {
            return .zero
        }
        
        /// 4. 실제 이미지 표시 크기 계산
        let displaySize = CGSize(
            width: imageSize.width * scale,
            height: imageSize.height * scale
        )
        
        guard isValidSize(displaySize) else {
            return .zero
        }
        
        /// 5. 중앙 정렬 위치 계산
        let origin = CGPoint(
            x: (canvasSize.width - displaySize.width) / 2,
            y: (canvasSize.height - displaySize.height) / 2
        )
        
        /// 6. 실제 이미지 표시 영역 반환
        return CGRect(
            origin: origin,
            size: displaySize
        )
        
    }
    
}

// MARK: - Validation

private extension PhotoCanvasLayout {
    
    static func isValidSize(
        _ size: CGSize
    ) -> Bool {
        
        size.width.isFinite
            && size.height.isFinite
            && size.width > 0
            && size.height > 0
        
    }
    
}
