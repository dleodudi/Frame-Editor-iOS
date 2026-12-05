//
//  PhotoCanvasView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct PhotoCanvasView: View {
    
    let onSelectPhoto: () -> Void
    
    var body: some View {
        emptyView
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
            .background(AppColors.surface)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.lg
                )
            )
            .overlay {
                RoundedRectangle(
                    cornerRadius: AppRadius.lg
                )
                .strokeBorder(
                    AppColors.divider,
                    lineWidth: 1
                )
                .allowsHitTesting(false)
            }
    }
    
}

// MARK: - Components

private extension PhotoCanvasView {
    
    var emptyView: some View {
        VStack(spacing: AppSpacing.md) {
            
            placeholderIcon
            
            VStack(spacing: AppSpacing.xs) {
                
                Text("Add a Photo")
                    .font(AppTypography.sectionTitle)
                    .foregroundStyle(AppColors.primaryText)
                
                Text("Choose a photo to start editing.")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
                
            }
            
            selectPhotoButton
            
        }
        .padding(AppSpacing.lg)
    }
    
    var placeholderIcon: some View {
        Image(systemName: "photo.badge.plus")
            .font(
                .system(
                    size: 32,
                    weight: .light
                )
            )
            .foregroundStyle(AppColors.accent)
            .frame(width: 80, height: 80)
            .background(
                AppColors.accent.opacity(0.12)
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.xl
                )
            )
    }
    
    var selectPhotoButton: some View {
        Button(action: onSelectPhoto) {
            HStack(spacing: AppSpacing.xs) {
                
                Image(systemName: "plus")
                
                Text("Select Photo")
            }
            .font(AppTypography.headline)
            .foregroundStyle(.white)
            .padding(.horizontal, AppSpacing.lg)
            .frame(height: 44)
            .background(AppColors.primaryGradient)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.md
                )
            )
        }
        .buttonStyle(.plain)
    }
    
}

// MARK: - Preview

#Preview {
    PhotoCanvasView {
        print("Select photo tapped")
    }
    .frame(height: 400)
    .padding(AppSpacing.lg)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
