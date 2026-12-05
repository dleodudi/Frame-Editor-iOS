//
//  PhotoEditorView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct PhotoEditorView: View {
    
    let project: Project?
    
    var body: some View {
        VStack(spacing: AppSpacing.md) {
            
            Image(systemName: "photo")
                .font(
                    .system(
                        size: 48,
                        weight: .light
                    )
                )
                .foregroundStyle(AppColors.accent)
            
            Text("Photo Editor")
                .font(AppTypography.largeTitle)
                .foregroundStyle(AppColors.primaryText)
            
            Text(project?.name ?? "New Photo Project")
                .font(AppTypography.body)
                .foregroundStyle(AppColors.secondaryText)
            
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background {
            AppColors.background
                .ignoresSafeArea()
        }
        .navigationTitle("Photo Editor")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        PhotoEditorView(project: nil)
    }
    .preferredColorScheme(.dark)
}
