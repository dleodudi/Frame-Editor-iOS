//
//  HomeView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/4/26.
//

import SwiftUI

struct HomeView: View {
    
    /// HomeView가 ViewModel을 소유하고 관리하는 구조다
    /// SwiftUI는 View의 body를 여러 번 평가할 수 있고 View 구조체 자체도 다시 생성될 수 있다
    /// @State를 사용하면 동일한 View identity가 유지되는 동안 SwiftUI가 관리하는 상태 저장소에 ViewModel 참조가 유지된다
    /// 또한 HomeViewModel이 @Observable이기 때문에 View에서 읽고 있는 데이터가 변경되면 화면에 반영될 수 있다
    @State private var viewModel: HomeViewModel
    
    /// MVVM을 사용한다고 모든 상태를 ViewModel에 넣지 않아도 된다
    /// Sheet의 표시 여부는 HomeView 내부에서만 사용하는 단순한 UI 상태이므로 @State로 관리하는 것이 적절하다
    /// 반면 프로젝트 목록 관리, 삭제, 정력, 저장 등은 데이터와 관련된 로직이므로 ViewModel이나 별도의 저장소에서 담당하도록 구성해야 한다
    @State private var isNewProjectSheetPresented = false
    
    /// MockData를 ViewModel 내부에 직접 고정하지 않고 외부에서 전달할 수 있도록 설계
    /// 이를 통해 동일한 HomeView를 다양한 데이터로 테스트 가능하다
    /// 이것은 간단한 의존성 주입(Dependency Injection)의 형태다
    /// 현재는 HomeView의 기본 인자로 MockData를 사용하지만 실제 저장소가 구현되면 해당 부분을 교체할 예정
    init(projects: [Project] = ProjectMockData.projects) {
        _viewModel = State(
            initialValue: HomeViewModel(
                projects: projects
            )
        )
    }
    
    var body: some View {
        ScrollView {
            VStack(
                alignment: .leading,
                spacing: AppSpacing.xl
            ) {
                
                HomeHeaderView {
                    print("Settings tapped")
                }
                
                // MARK: - Editor Card
                
                EditorSelectionView { type in
                    print("\(type.rawValue) editor selected")
                }
                
                // MARK: - Recent Projects
                
                RecentProjectsView(
                    projects: viewModel.recentProjects,
                    onSeeAll: {
                        print("See all projects")
                    },
                    onProjectSelected: { project in
                        print("Selected: \(project.name)")
                    },
                    ///
                    onProjectDeleted: { project in
                        viewModel.deleteProject(id: project.id)
                    }
                )
                
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.lg)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
        }
        .scrollIndicators(.hidden)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background {
            AppColors.background
                .ignoresSafeArea()
        }
        /// safeAreaInset은 단순히 View를 겹처서 표시하는 것이 아니라 해당 콘텐츠의 크기만큼 사용 가능한 Safe Area를 조정한다
        /// 따라서 최근 프로젝트 목록이 길어지더라도 마지막 프로젝트가 하단 버튼에 가려지지 않는다
        .safeAreaInset(edge: .bottom, spacing: 0) {
            bottomActionView
        }
        .sheet(
            isPresented: $isNewProjectSheetPresented
        ) {
            NewProjectSheet { type in
                
                isNewProjectSheetPresented = false
                
                print("New \(type.rawValue) project selected")
                
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(AppRadius.xl)
            .presentationBackground(AppColors.surface)
        }
    }
    
}

// MARK: - Components

private extension HomeView {
    
    var bottomActionView: some View {
        NewProjectButton {
            isNewProjectSheetPresented = true
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.sm)
        .background(
            AppColors.background
                .ignoresSafeArea(edges: .bottom)
        )
    }
    
}

// MARK: - Preview

#Preview("Projects") {
    HomeView()
        .preferredColorScheme(.dark)
}

#Preview("Empty") {
    HomeView(projects: [])
        .preferredColorScheme(.dark)
}
