//
//  VideoEditorView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct VideoEditorView: View {

    let project: Project?

    var body: some View {
        VStack(spacing: AppSpacing.md) {

            Image(systemName: "play.rectangle")
                .font(
                    .system(
                        size: 48,
                        weight: .light
                    )
                )
                .foregroundStyle(AppColors.accent)

            Text("Video Editor")
                .font(AppTypography.largeTitle)
                .foregroundStyle(AppColors.primaryText)

            Text(project?.name ?? "New Video Project")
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
        .navigationTitle("Video Editor")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        VideoEditorView(project: nil)
    }
    .preferredColorScheme(.dark)
}
