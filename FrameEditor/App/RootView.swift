//
//  ContentView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/4/26.
//

import SwiftUI

struct RootView: View {
    
    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            
            VStack(spacing: AppSpacing.xs) {
                
                Text("Frame Editor")
                    .font(AppTypography.largeTitle)
                    .foregroundStyle(AppColors.primaryText)
                
                Text("Every frame, your way.")
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.secondaryText)
                
            }
            
            Text("Design System")
                .font(AppTypography.sectionTitle)
                .foregroundStyle(AppColors.primaryText)
                .frame(maxWidth: .infinity)
                .padding(AppSpacing.lg)
                .background(AppColors.surface)
                .clipShape(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                )
            
            Text("새 프로젝트")
                .font(AppTypography.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(AppSpacing.md)
                .background(AppColors.primaryGradient)
                .clipShape(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                )
        }
        .padding(.horizontal, AppSpacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            AppColors.background
                .ignoresSafeArea()
        }
    }
    
}

#Preview {
    RootView()
        .preferredColorScheme(.dark)
}
