//
//  PhotoEditorHeaderView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct PhotoEditorHeaderView: View {
    
    let title: String
    
    let canExport: Bool
    
    let onBack: () -> Void
    
    let onExport: () -> Void
    
    var body: some View {
        /// ZStack을 사용하면 좌우 버튼의 너비가 서로 달라도 제목을 화면 중앙에 배치하기 쉽다
        /// 제목의 좌우에 84pt의 여백을 둔 것은 버튼과 제목이 겹치지 않도록 하기 위한 현재 레이아웃 기준이다
        ZStack {
            
            Text(title)
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(1)
                .padding(.horizontal, 84)
            
            HStack {
                
                backButton
                
                Spacer()
                
                exportButton
                
            }
            
        }
        .frame(height: 48)
    }
    
}

// MARK: - Components

private extension PhotoEditorHeaderView {
    
    var backButton: some View {
        Button(action: onBack) {
            Image(systemName: "chevron.left")
                .font(
                    .system(
                        size: 20,
                        weight: .semibold
                    )
                )
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Back")
    }
    
    var exportButton: some View {
        Button(action: onExport) {
            Text("Export")
                .font(AppTypography.headline)
                .foregroundStyle(
                    canExport
                        ? Color.white
                        : AppColors.secondaryText
                )
                .padding(.horizontal, AppSpacing.md)
                .frame(height: 44)
                .background {
                    if canExport {
                        AppColors.primaryGradient
                    } else {
                        AppColors.card
                    }
                }
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: AppRadius.md
                    )
                )
        }
        .buttonStyle(.plain)
        .disabled(!canExport)
    }
    
}

// MARK: - Preview

#Preview {
    VStack(spacing: AppSpacing.lg) {

        PhotoEditorHeaderView(
            title: "Photo Editor",
            canExport: false,
            onBack: {},
            onExport: {}
        )

        PhotoEditorHeaderView(
            title: "Photo Editor",
            canExport: true,
            onBack: {},
            onExport: {}
        )
    }
    .padding(AppSpacing.lg)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
