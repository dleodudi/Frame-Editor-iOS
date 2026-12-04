//
//  ProjectCardView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct ProjectCardView: View {
    
    let project: Project
    
    let onTap: () -> Void
    
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            
            Button(action: onTap) {
                HStack(spacing: AppSpacing.sm) {
                    
                    thumbnailView
                    
                    projectInformation
                    
                    Spacer(minLength: 0)
                    
                }
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            menuButton
        }
        .padding(AppSpacing.sm)
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.lg
            )
        )
    }
    
}

// MARK: - Components

private extension ProjectCardView {
    
    var thumbnailView: some View {
        Image(systemName: thumbnailIcon)
            .font(.system(size: 26, weight: .medium))
            .foregroundStyle(AppColors.accent)
            .frame(width: 64, height: 64)
            .background(AppColors.card)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.sm
                )
            )
    }
    
    var projectInformation: some View {
        VStack(
            alignment: .leading,
            spacing: AppSpacing.xxs
        ) {
            Text(project.name)
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(1)
            
            Text(projectDescription)
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.secondaryText)
            
            Text(
                project.updatedAt,
                format: .dateTime.month(.abbreviated).day()
            )
            .font(AppTypography.small)
            .foregroundStyle(AppColors.secondaryText)
        }
    }
    
    var menuButton: some View {
        Menu {
            /// ProjectCardView가 직접 프로젝트 데이터를 삭제하지 않고
            /// View는 이벤트를 전달하고 ViewModel은 데이터를 변경하고 SwiftUI는 변경된 상태를 화면에 반영하는 구조다.
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
            
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(AppColors.secondaryText)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Project options")
    }
    
}

// MARK: - Display Information

private extension ProjectCardView {
    
    var thumbnailIcon: String {
        switch project.type {
        case .photo:
            return "photo"
        case .video:
            return "film"
        }
    }
    
    var projectDescription: String {
        switch project.type {
        case .photo:
            return "Photo"
        case .video:
            guard let duration = project.duration else {
                return "Video"
            }
            
            return "Video · \(formattedDuration(duration))"
        }
    }
    
    /// 영상의 재생시간은 TimeInterval을 사용해서 초 단위로 저장하고, UI에서 읽기 쉬운 형태로 변환한다
    /// AVFoundation을 사용하면 CMTime이라는 타입을 많이 사용하는데 실제 영상 편집 엔진에서는 프레임 단위의
    /// 정밀한 시간 처리를 위해 CMTime을 사용하고, 현재 모델의 TimeInterval은 목록 표시용 메타데이터로 활용한다
    func formattedDuration(
        _ duration: TimeInterval
    ) -> String {
        let totalSeconds = Int(duration)
        
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        
        if hours > 0 {
            return String(
                format: "%02d:%02d:%02d",
                hours,
                minutes,
                seconds
            )
        }
        
        return String(
            format: "%02d:%02d",
            minutes,
            seconds
        )
    }
    
}

// MARK: - Preview

#Preview {
    ProjectCardView(
        project: ProjectMockData.projects[0],
        onTap: {},
        onDelete: {}
    )
    .padding(AppSpacing.lg)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
