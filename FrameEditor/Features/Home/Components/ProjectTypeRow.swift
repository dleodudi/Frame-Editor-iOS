//
//  ProjectTypeRow.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

/// 기존 EditorCardView와 분리하는 이유는
/// 재사용성을 높인다고 모든 UI를 하나의 컴포넌트로 합칠 필요는 없다
/// 데이터 모델은 공유하되, UI의 목적과 구조가 다르면 별도의 View로 관리하는 것이 오히려 유지보수에 유리하다
struct ProjectTypeRow: View {
    
    let type: EditorType
    
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.sm) {
                
                iconView
                
                informationView
                
                Spacer(minLength: 0)
                
                Image(systemName: "chevron.right")
                    .font(
                        .system(
                            size: 14,
                            weight: .semibold
                        )
                    )
                    .foregroundStyle(
                        AppColors.secondaryText
                    )
            }
            .padding(AppSpacing.md)
            .frame(maxWidth: .infinity)
            .background(AppColors.card)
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
        .accessibilityLabel(type.projectTitle)
        .accessibilityHint(type.projectSubtitle)
    }
    
}

// MARK: - Components

private extension ProjectTypeRow {
    
    var iconView: some View {
        Image(systemName: type.iconName)
            .font(
                .system(
                    size: 22,
                    weight: .medium
                )
            )
            .foregroundStyle(AppColors.accent)
            .frame(width: 48, height: 48)
            .background(
                AppColors.accent.opacity(0.15)
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.md
                )
            )
    }
    
    var informationView: some View {
        VStack(
            alignment: .leading,
            spacing: AppSpacing.xxs
        ) {
            Text(type.projectTitle)
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.primaryText)
            
            Text(type.projectSubtitle)
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.secondaryText)
        }
    }
    
}

// MARK: - Display Information

private extension ProjectTypeRow {
    
    var title: String {
        switch type {
        case .photo:
            return "Photo Project"
        case .video:
            return "Video Project"
        }
    }
    
    var subtitle: String {
        switch type {
        case .photo:
            return "Create a new photo project"
        case .video:
            return "Create a new video project"
        }
    }
    
    var iconName: String {
        switch type {
        case .photo:
            return "photo"
        case .video:
            return "play.rectangle"
        }
    }
    
}

// MARK: - Preview

#Preview {
    VStack(spacing: AppSpacing.sm) {

        ProjectTypeRow(type: .photo) {}

        ProjectTypeRow(type: .video) {}
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
