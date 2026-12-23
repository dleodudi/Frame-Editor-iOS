//
//  PhotoCropAspectRatioIcon.swift
//  FrameEditor
//
//  Created by 이머영 on 12/23/26.
//

import SwiftUI

/// Crop 비율에 해당하는 형태를 표시하는 아이콘
struct PhotoCropAspectRatioIcon: View {
    
    // MARK: - Properties
    
    let aspectRatio: PhotoCropAspectRatio
    
    let imageSize: CGSize
    
    let isSelected: Bool
    
    private let iconSize: CGFloat = 32
    
    private let lineWidth: CGFloat = 1.8
    
    private var iconColor: Color {
        
        isSelected
            ? AppColors.accent
            : AppColors.secondaryText
        
    }
    
    // MARK: - Body
    
    var body: some View {
        
        ZStack {
            
            if aspectRatio == .free {
                freeCropIcon
            } else {
                fixedRatioIcon
            }
            
        }
        .frame(
            width: iconSize,
            height: iconSize
        )
        .accessibilityHidden(true)
        
    }
    
}

// MARK: - Free Crop Icon

private extension PhotoCropAspectRatioIcon {
    
    var freeCropIcon: some View {
        
        Image(systemName: "crop")
            .font(
                .system(
                    size: 24,
                    weight: .medium
                )
            )
            .foregroundStyle(iconColor)
        
    }
    
}

// MARK: - Fixed Ratio Icon

private extension PhotoCropAspectRatioIcon {
    
    var fixedRatioIcon: some View {
        
        let size = makeIconSize()
        
        return RoundedRectangle(
            cornerRadius: 2
        )
        .strokeBorder(
            iconColor,
            lineWidth: lineWidth
        )
        .frame(
            width: size.width,
            height: size.height
        )
        
    }
    
    /// 선택한 비율을 아이콘 영역 내부에 맞춘다
    func makeIconSize() -> CGSize {
        
        let ratio = aspectRatio.ratio(
            for: imageSize
        ) ?? 1
        
        let maximumLength: CGFloat = 26
        
        guard ratio.isFinite,
              ratio > 0
        else {
            return CGSize(
                width: maximumLength,
                height: maximumLength
            )
        }
        
        if ratio >= 1 {
            
            return CGSize(
                width: maximumLength,
                height: maximumLength / ratio
            )
            
        } else {
            
            return CGSize(
                width: maximumLength * ratio,
                height: maximumLength
            )
            
        }
        
    }
    
}

// MARK: - Preview

#Preview {

    VStack(spacing: AppSpacing.lg) {

        LazyVGrid(
            columns: Array(
                repeating: GridItem(.flexible()),
                count: 3
            ),
            spacing: AppSpacing.xl
        ) {

            ForEach(
                PhotoCropAspectRatio.allCases
            ) { aspectRatio in

                VStack(spacing: AppSpacing.xs) {

                    PhotoCropAspectRatioIcon(
                        aspectRatio: aspectRatio,
                        imageSize: CGSize(
                            width: 400,
                            height: 300
                        ),
                        isSelected: true
                    )

                    Text(aspectRatio.title)
                        .font(AppTypography.caption)
                        .foregroundStyle(
                            AppColors.primaryText
                        )
                }
            }
        }
    }
    .padding(AppSpacing.xl)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
    
}
