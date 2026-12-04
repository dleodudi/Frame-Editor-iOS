//
//  RecentProjectsView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct RecentProjectsView: View {
    
    let projects: [Project]
    
    let onSeeAll: () -> Void
    
    let onProjectSelected: (Project) -> Void
    
    let onProjectDeleted: (Project) -> Void
    
    var body: some View {
        VStack(
            alignment: .leading,
            spacing: AppSpacing.md
        ) {
            sectionHeader
            
            if projects.isEmpty {
                emptyView
            } else {
                projectList
            }
        }
    }
}

// MARK: - Components

private extension RecentProjectsView {
    
    var sectionHeader: some View {
        HStack {
            
            Text("Recent Projects")
                .font(AppTypography.sectionTitle)
                .foregroundStyle(AppColors.primaryText)
            
            Spacer()
            
            if !projects.isEmpty {
                Button(action: onSeeAll) {
                    Text("See All")
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.accent)
                }
                .buttonStyle(.plain)
            }
            
        }
    }
    
    var projectList: some View {
        VStack(spacing: AppSpacing.sm) {
            
            ForEach(projects) { project in
                
                ProjectCardView(
                    project: project,
                    onTap: {
                        onProjectSelected(project)
                    },
                    onDelete: {
                        onProjectDeleted(project)
                    }
                )
                
            }
            
        }
    }
    
    var emptyView: some View {
        VStack(spacing: AppSpacing.sm) {
            
            Image(systemName: "folder")
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(AppColors.secondaryText)
            
            Text("No recent projects")
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.primaryText)
            
            Text("Start editing to create your first project.")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center)
            
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.xxl)
        .padding(.horizontal, AppSpacing.md)
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.lg
            )
        )
    }
    
}

// MARK: - Preview

#Preview("Projects") {
    RecentProjectsView(
        projects: ProjectMockData.projects,
        onSeeAll: {},
        onProjectSelected: { _ in },
        onProjectDeleted: { _ in }
    )
    .padding(AppSpacing.lg)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}

#Preview("Empty") {
    RecentProjectsView(
        projects: [],
        onSeeAll: {},
        onProjectSelected: { _ in },
        onProjectDeleted: { _ in }
    )
    .padding(AppSpacing.lg)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
