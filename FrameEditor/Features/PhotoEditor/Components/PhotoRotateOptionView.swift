//
//  PhotoRotateOptionView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/18/26.
//

import SwiftUI

struct PhotoRotateOptionView: View {
    
    let title: String
    let iconName: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        
        Button(action: action) {
            
            VStack(spacing: AppSpacing.xs) {
                
                Image(systemName: iconName)
                    .font(
                        .system(
                            size: 22,
                            weight: .medium
                        )
                    )
                
                Text(title)
                    .font(AppTypography.caption)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
            }
            .foregroundStyle(
                isSelected
                    ? AppColors.accent
                    : AppColors.primaryText
            )
            .frame(maxWidth: .infinity)
            .frame(height: 76)
            .background(
                isSelected
                    ? AppColors.accent.opacity(0.15)
                    : AppColors.card
            )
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
                    isSelected
                        ? AppColors.accent
                        : Color.clear,
                    lineWidth: 1
                )
                
            }
            .contentShape(Rectangle())
            
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
        
    }
    
}

// MARK: - Preview

#Preview {

    HStack(spacing: AppSpacing.xs) {

        PhotoRotateOptionView(
            title: "Left",
            iconName: "rotate.left",
            isSelected: false,
            action: {}
        )

        PhotoRotateOptionView(
            title: "Right",
            iconName: "rotate.right",
            isSelected: false,
            action: {}
        )

        PhotoRotateOptionView(
            title: "Flip H",
            iconName: "arrow.left.and.right.righttriangle.left.righttriangle.right",
            isSelected: true,
            action: {}
        )

        PhotoRotateOptionView(
            title: "Flip V",
            iconName: "arrow.up.and.down",
            isSelected: false,
            action: {}
        )
    }
    .padding(AppSpacing.md)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
