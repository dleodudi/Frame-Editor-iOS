//
//  PhotoCropGridView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/19/26.
//

import SwiftUI

/// Crop 영역 내부의 3x3 가이드라인
struct PhotoCropGridView: View {
    
    var body: some View {
        
        GeometryReader { geometry in
            
            Path { path in
                
                let width = geometry.size.width
                let height = geometry.size.height
                
                // 세로 가이드라인
                for index in 1..<3 {
                    
                    let x = width * CGFloat(index) / 3
                    
                    path.move(
                        to: CGPoint(
                            x: x,
                            y: 0
                        )
                    )
                    
                    path.addLine(
                        to: CGPoint(
                            x: x,
                            y: height
                        )
                    )
                    
                }
                
                // 가로 가이드라인
                for index in 1..<3 {
                    
                    let y = height * CGFloat(index) / 3
                    
                    path.move(
                        to: CGPoint(
                            x: 0,
                            y: y
                        )
                    )
                    
                    path.addLine(
                        to: CGPoint(
                            x: width,
                            y: y
                        )
                    )
                    
                }
                
            }
            .stroke(
                Color.white.opacity(0.4),
                lineWidth: 1
            )
            
        }
        /// Grid는 시각적인 요소일 뿐이므로 사용자의 Gesture를 가로채지 않도록 설정
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        
    }
    
}

// MARK: - Preview

#Preview {

    PhotoCropGridView()
        .frame(
            width: 240,
            height: 180
        )
        .border(
            Color.white,
            width: 1
        )
        .padding(AppSpacing.xl)
        .background(AppColors.background)
        .preferredColorScheme(.dark)
    
}
