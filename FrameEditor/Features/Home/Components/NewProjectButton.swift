//
//  NewProjectButton.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct NewProjectButton: View {
    
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.xs) {
                
                Image(systemName: "plus")
                    .font(
                        .system(
                            size: 18,
                            weight: .semibold
                        )
                    )
                
                Text("New Project")
                    .font(AppTypography.headline)
                
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(AppColors.primaryGradient)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.lg
                )
            )
            .contentShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.lg
                )
            )
        }
        .buttonStyle(.plain)
    }
    
}

// MARK: - Preview

#Preview {
    NewProjectButton {
        print("New project tapped")
    }
    .padding(AppSpacing.lg)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
