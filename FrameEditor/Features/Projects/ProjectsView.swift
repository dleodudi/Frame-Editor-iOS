//
//  ProjectsView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct ProjectsView: View {
    
    let viewModel: HomeViewModel
    
    let onProjectSelected: (Project) -> Void
    
    var body: some View {
        ScrollView {
            /// LazyVStack은 필요한 시점에 하위 View를 구성해 긴 목록에 유리하다
            /// 실제 LazyVStack은 화면 주변의 콘텐츠를 미리 준비할 수도 있다
            LazyVStack(spacing: AppSpacing.sm) {
                
                ForEach(sortedProjects) { project in
                    
                    ProjectCardView(
                        project: project,
                        onTap: {
                            onProjectSelected(project)
                        },
                        onDelete: {
                            viewModel.deleteProject(
                                id: project.id
                            )
                        }
                    )
                    
                }
                
            }
            .padding(AppSpacing.lg)
        }
        .scrollIndicators(.hidden)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .overlay {
            if viewModel.projects.isEmpty {
                
                ContentUnavailableView(
                    "No Projects",
                    systemImage: "folder",
                    description: Text(
                        "Your projects will appear hear."
                    )
                )
                
            }
        }
        .background {
            AppColors.background
                .ignoresSafeArea()
        }
        .navigationTitle("Projects")
        .navigationBarTitleDisplayMode(.inline)
    }
    
}

// MARK: - Display Information

private extension ProjectsView {
    
    var sortedProjects: [Project] {
        viewModel.projects.sorted {
            $0.updatedAt > $1.updatedAt
        }
    }
    
}

// MARK: - Preview

#Preview {
    NavigationStack {
        ProjectsView(
            viewModel: HomeViewModel(
                projects: ProjectMockData.projects
            ),
            onProjectSelected: { _ in }
        )
    }
    .preferredColorScheme(.dark)
}
