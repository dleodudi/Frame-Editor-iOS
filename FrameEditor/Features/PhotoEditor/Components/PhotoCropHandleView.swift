//
//  PhotoCropHandleView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/19/26.
//

import SwiftUI

/// Crop 영역의 모서리에 표시되는 L자 형태의 크기 조절 핸들
struct PhotoCropHandleView: View {
    
    // MARK: - Constants
    
    static let touchAreaSize: CGFloat = 44
    
    static var requiredInset: CGFloat {
        touchAreaSize / 2
    }
    
    // MARK: - Properties
    
    let handle: PhotoCropHandle
    
    /// 실제 표시되는 Handle의 크기는 20pt지만 터치 영역은 44pt로 설정했다
    /// 작은 모서시를 정확하게 터치해야 하는 불편함을 줄이기 위한 설계
    private let handleLength: CGFloat = 20
    
    private let lineWidth: CGFloat = 3
    
    // MARK: - Body
    
    var body: some View {
        
        ZStack {
            
            Color.clear
            
            Path { path in
                
                let center = Self.touchAreaSize / 2
                
                let horizontalDirection: CGFloat
                
                let verticalDirection: CGFloat
                
                switch handle {
                    
                case .topLeft:
                    horizontalDirection = 1
                    verticalDirection = 1
                    
                case .topRight:
                    horizontalDirection = -1
                    verticalDirection = 1
                    
                case .bottomLeft:
                    horizontalDirection = 1
                    verticalDirection = -1
                    
                case .bottomRight:
                    horizontalDirection = -1
                    verticalDirection = -1
                    
                }
                
                path.move(
                    to: CGPoint(
                        x: center + handleLength * horizontalDirection,
                        y: center
                    )
                )
                
                path.addLine(
                    to: CGPoint(
                        x: center,
                        y: center
                    )
                )
                
                path.addLine(
                    to: CGPoint(
                        x: center,
                        y: center + handleLength * verticalDirection
                    )
                )
                
            }
            .stroke(
                Color.white,
                style: StrokeStyle(
                    lineWidth: lineWidth,
                    lineCap: .square,
                    lineJoin: .miter
                )
            )
            
        }
        .frame(
            width: Self.touchAreaSize,
            height: Self.touchAreaSize
        )
        .contentShape(Rectangle())
        
    }
    
}

// MARK: - Preview

#Preview {

    VStack(spacing: AppSpacing.lg) {

        HStack(spacing: AppSpacing.xxl) {

            PhotoCropHandleView(
                handle: .topLeft
            )

            PhotoCropHandleView(
                handle: .topRight
            )
        }

        HStack(spacing: AppSpacing.xxl) {

            PhotoCropHandleView(
                handle: .bottomLeft
            )

            PhotoCropHandleView(
                handle: .bottomRight
            )
        }
    }
    .padding(AppSpacing.xl)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
    
}
