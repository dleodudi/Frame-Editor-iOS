//
//  EditorCardView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct EditorCardView: View {
    
    let type: EditorType
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(
                alignment: .leading,
                spacing: AppSpacing.md
            ) {
                editorIcon
                
                Spacer(minLength: 0)
                
                editorInformation
                
                arrowIcon
            }
            .padding(AppSpacing.md)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .frame(height: 200)
            .background(cardBackground)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.xl
                )
            )
            /// SwiftUI에서는 화면에 보이는 영역과 실제 터치 가능한 영역이 항상 동일하지는 않다
            /// contentShape를 사용하면 카드 내부의 빈 공간을 포함한 둥근 사각형 전체를 터치 영역으로 지정할 수 있다
            .contentShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.xl
                )
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
    
}

// MARK: - Components

private extension EditorCardView {
    
    var editorIcon: some View {
        Image(systemName: iconName)
            .font(.system(size: 22, weight: .medium))
            .foregroundStyle(iconColor)
            .frame(width: 48, height: 48)
            .background(iconBackground)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.md
                )
            )
    }
    
    var editorInformation: some View {
        VStack(
            alignment: .leading,
            spacing: AppSpacing.xxs
        ) {
            Text(title)
                .font(AppTypography.headline)
                .foregroundStyle(titleColor)
            
            Text(subtitle)
                .font(AppTypography.caption)
                .foregroundStyle(subtitleColor)
        }
    }
    
    var arrowIcon: some View {
        HStack {
            Spacer()
            
            Image(systemName: "arrow.right")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(iconColor)
        }
    }
    
}

// MARK: - Style

private extension EditorCardView {
    
    var title: String {
        switch type {
        case .photo:
            return "Photo Editor"
        case .video:
            return "Video Editor"
        }
    }
    
    var subtitle: String {
        switch type {
        case .photo:
            return "Edit your photos"
        case .video:
            return "Edit your videos"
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
    
    var titleColor: Color {
        type == .photo ? .white : AppColors.primaryText
    }
    
    var subtitleColor: Color {
        type == .photo ? .white.opacity(0.8) : AppColors.secondaryText
    }
    
    var iconColor: Color {
        type == .photo ? .white : AppColors.accent
    }
    
    var iconBackground: Color {
        type == .photo ? .white.opacity(0.18) : AppColors.accent.opacity(0.15)
    }
    
    /// 사진 편집 카드와 영상 편집 카드의 배경 타입은 다르다.
    /// 일반적인 some View 반환 프로퍼티는 하나의 구체적인 반환 타입을 가져야 하지만
    /// @ViewBuilder를 사용하면 서로 다른 View 타입을 조건에 따라 구성할 수 있다.
    /// 컴파일러는 내부적으로 조건부 View 구조를 만들어서 하나의 구체적인 타입으로 처리한다.
    /// 두 타입을 무조건 AnyView로 감쌀 필요가 없는 것이다.
    @ViewBuilder
    var cardBackground: some View {
        switch type {
        case .photo:
            AppColors.primaryGradient
        case .video:
            AppColors.card
        }
    }
    
}

// MARK: - Preview

#Preview {
    HStack(spacing: AppSpacing.sm) {
        EditorCardView(type: .photo) {}
        EditorCardView(type: .video) {}
    }
    .padding(AppSpacing.lg)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
