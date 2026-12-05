//
//  ContentView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/4/26.
//

import SwiftUI

struct RootView: View {
    
    /// 현재 앱의 이동 경로
    @State private var path: [AppRoute] = []
    
    @State private var homeViewModel = HomeViewModel(
        projects: ProjectMockData.projects
    )
    
    var body: some View {
        /// Binding을 통해 배열의 변경 사항을 화면 전환에 반영한다
        NavigationStack(path: $path) {
            
            HomeView(
                viewModel: homeViewModel,
                onNavigate: navigate
            )
            /// path에 AppRoute가 추가됐을 때 어떤 View를 표시할지 정의하는 부분이다
            .navigationDestination(
                for: AppRoute.self
            ) { route in
                
                destinationView(for: route)
                
            }
            
        }
        .tint(AppColors.accent)
    }
    
}

// MARK: - Navigation

private extension RootView {
    
    func navigate(_ route: AppRoute) {
        path.append(route)
    }
    
    @ViewBuilder
    func destinationView(
        for route: AppRoute
    ) -> some View {
        
        switch route {
        case .photoEditor(let project):
            PhotoEditorView(project: project)
        case .videoEditor(let project):
            VideoEditorView(project: project)
        case .projects:
            ProjectsView(
                viewModel: homeViewModel,
                onProjectSelected: { project in
                    
                    switch project.type {
                    case .photo:
                        navigate(
                            .photoEditor(project: project)
                        )
                    case .video:
                        navigate(
                            .videoEditor(project: project)
                        )
                    }
                    
                }
            )
        case .settings:
            SettingsView()
        }
    }
    
}

// MARK: - Preview

#Preview {
    RootView()
        .preferredColorScheme(.dark)
}
