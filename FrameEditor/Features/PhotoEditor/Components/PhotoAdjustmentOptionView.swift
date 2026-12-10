//
//  PhotoAdjustmentOptionView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/10/26.
//

import Foundation
import SwiftUI

struct PhotoAdjustmentOptionView: View {
    
    let type: PhotoAdjustmentType
    
    /// 현재 선택된 속성과 실제 변경된 속성을 독립적으로 관리해야 한다
    /// isSelected          isModified          의미
    /// true                     false                    선택됨, 기본값 유지
    /// true                     true                     선택된, 설정값 변경
    /// false                    true                     다른 속성 선택 중, 변경값 유지
    /// false                    false                    선택되지 않음, 기본값 유지
    let isSelected: Bool
    
    let isModified: Bool
    
    let action: () -> Void
    
    var body: some View {
        
        Button(action: action) {
            
            VStack(spacing: AppSpacing.xs) {
                
                Image(systemName: type.iconName)
                    .font(
                        .system(
                            size: 22,
                            weight: .medium
                        )
                    )
                
                Text(type.title)
                    .font(AppTypography.caption)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                Circle()
                    .fill(
                        isModified
                            ? AppColors.accent
                            : Color.clear
                    )
                    .frame(width: 4, height: 4)
                
            }
            .foregroundStyle(foregroundColor)
            .frame(maxWidth: .infinity)
            .frame(maxWidth: 76)
            .background(backgroundColor)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.md
                )
            )
            .contentShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.md
                )
            )
            
        }
        .buttonStyle(.plain)
        .accessibilityLabel(type.title)
        .accessibilityValue(
            isModified ? "Modified" : "Default"
        )
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
        
    }
    
}

// MARK: - Appearance

private extension PhotoAdjustmentOptionView {
    
    var foregroundColor: Color {
        
        isSelected
            ? AppColors.accent
            : AppColors.secondaryText
        
    }
    
    var backgroundColor: Color {
        
        isSelected
            ? AppColors.accent.opacity(0.15)
            : AppColors.card
        
    }
    
}

// MARK: - Preview

#Preview {

    HStack(spacing: AppSpacing.sm) {

        PhotoAdjustmentOptionView(
            type: .brightness,
            isSelected: true,
            isModified: true,
            action: {}
        )

        PhotoAdjustmentOptionView(
            type: .contrast,
            isSelected: false,
            isModified: true,
            action: {}
        )

        PhotoAdjustmentOptionView(
            type: .saturation,
            isSelected: false,
            isModified: false,
            action: {}
        )
    }
    .padding(AppSpacing.md)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
