//
//  PhotoToolPanelView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct PhotoToolPanelView: View {
    
    let selectedTool: PhotoEditorTool
    
    let hasImage: Bool
    
    var body: some View {
        VStack(spacing: AppSpacing.xs) {
            
            Image(systemName: selectedTool.iconName)
                .font(
                    .system(
                        size: 22,
                        weight: .medium
                    )
                )
                .foregroundStyle(AppColors.secondaryText)
            
            Text(selectedTool.title)
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.primaryText)
            
            Text(
                hasImage
                    ? "Editing tools coming soon."
                    : "Select a photo to start editing."
            )
            .font(AppTypography.caption)
            .foregroundStyle(AppColors.secondaryText)
            
        }
        .frame(maxWidth: .infinity)
        .frame(height: 100)
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.lg
            )
        )
    }
    
}

// MARK: - Preview

#Preview {
    PhotoToolPanelView(
        selectedTool: .adjust,
        hasImage: false
    )
    .padding(AppSpacing.lg)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
