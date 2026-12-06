//
//  PhotoLoadingView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/7/26.
//

import SwiftUI

struct PhotoLoadingView: View {
    
    var body: some View {
        
        VStack(spacing: AppSpacing.md) {
            
            ProgressView()
                .progressViewStyle(.circular)
                .tint(AppColors.accent)
                .controlSize(.large)
            
            VStack(spacing: AppSpacing.xs) {
                
                Text("Loading Photo...")
                    .font(AppTypography.headline)
                    .foregroundStyle(AppColors.primaryText)
                
                Text("Please wait a moment.")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.secondaryText)
                
            }
            
        }
        .padding(AppSpacing.lg)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background(
            AppColors.surface.opacity(0.94)
        )
        .accessibilityElement(children: .combine)
        
    }
    
}

// MARK: - Preview

#Preview {
    PhotoLoadingView()
        .frame(height: 400)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.lg
            )
        )
        .padding(AppSpacing.md)
        .background(AppColors.background)
        .preferredColorScheme(.dark)
}
