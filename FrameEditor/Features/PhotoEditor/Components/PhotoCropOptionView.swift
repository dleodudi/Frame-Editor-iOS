//
//  PhotoCropOptionView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/23/26.
//

import SwiftUI

/// 개별 Crop 비율 선택 버튼
struct PhotoCropOptionView: View {
    
    // MARK: - Properties
    
    let aspectRatio: PhotoCropAspectRatio
    
    let imageSize: CGSize
    
    let isSelected: Bool
    
    let action: () -> Void
    
    private let optionWidth: CGFloat = 66
    
    private let optionHeight: CGFloat = 76
    
    // MARK: - Body
    
    var body: some View {
        
        Button(action: action) {
            
            VStack(spacing: AppSpacing.xs) {
                
                PhotoCropAspectRatioIcon(
                    aspectRatio: aspectRatio,
                    imageSize: imageSize,
                    isSelected: isSelected
                )
                
                Text(aspectRatio.title)
                    .font(AppTypography.caption)
                    .foregroundStyle(
                        isSelected
                            ? AppColors.accent
                            : AppColors.secondaryText
                    )
                    .lineLimit(1)
                
            }
            .frame(
                width: optionWidth,
                height: optionHeight
            )
            .background(backgroundColor)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.md
                )
            )
            .overlay {
                
                RoundedRectangle(
                    cornerRadius: AppRadius.md
                )
                .strokeBorder(
                    borderColor,
                    lineWidth: 1
                )
                
            }
            .contentShape(Rectangle())
            
        }
        .buttonStyle(.plain)
        .accessibilityLabel(aspectRatio.title)
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
        
    }
    
}

// MARK: - Appearance

private extension PhotoCropOptionView {
    
    var backgroundColor: Color {
        
        isSelected
        ? AppColors.accent.opacity(0.15)
        : AppColors.card
        
    }
    
    var borderColor: Color {
        
        isSelected
        ? AppColors.accent
        : AppColors.divider
        
    }
    
}

// MARK: - Preview

#Preview {

    HStack(spacing: AppSpacing.sm) {

        PhotoCropOptionView(
            aspectRatio: .free,
            imageSize: CGSize(
                width: 400,
                height: 300
            ),
            isSelected: false,
            action: {}
        )

        PhotoCropOptionView(
            aspectRatio: .square,
            imageSize: CGSize(
                width: 400,
                height: 300
            ),
            isSelected: true,
            action: {}
        )

        PhotoCropOptionView(
            aspectRatio: .sixteenNine,
            imageSize: CGSize(
                width: 400,
                height: 300
            ),
            isSelected: false,
            action: {}
        )
    }
    .padding(AppSpacing.lg)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
    
}
