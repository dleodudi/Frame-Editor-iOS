//
//  PhotoCropMaskView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/19/26.
//

import SwiftUI

/// Crop 영역 외부를 어둡게 표시한다
///
/// Even-Odd Fill Rule을 이용하여 선택 영역 내부는 투명하게 유지한다
///
/// Even-Odd Fill Rule이란?
/// Path가 겹치는 횟루를 기준으로 내부를 채울지 결정하는 방식이다
///     영역                  Path 중첩 횟수      결과
///     Crop 외부         1회                        검은색 반투명
///     Crop 내부         2회                        투명
///     이미지 외부        0회                        투명
struct PhotoCropMaskView: View {
    
    let cropRect: CGRect
    
    // MARK: - Body
    
    var body: some View {
        
        GeometryReader { geometry in
            
            Path { path in
                
                // 전체 이미지 영역
                path.addRect(
                    CGRect(
                        origin: .zero,
                        size: geometry.size
                    )
                )
                
                // 투명하게 유지할 Crop 영역
                path.addRect(cropRect)
                
            }
            .fill(
                Color.black.opacity(0.6),
                style: FillStyle(
                    eoFill: true
                )
            )
            
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        
    }
    
}

#Preview {

    Rectangle()
        .fill(AppColors.accent)
        .frame(
            width: 300,
            height: 300
        )
        .overlay {

            PhotoCropMaskView(
                cropRect: CGRect(
                    x: 50,
                    y: 50,
                    width: 200,
                    height: 200
                )
            )
        }
        .padding(AppSpacing.xl)
        .background(AppColors.background)
        .preferredColorScheme(.dark)
    
}
