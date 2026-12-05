//
//  PhotoEditorView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct PhotoEditorView: View {
    
    @Environment(\.dismiss)
    private var dismiss
    
    @State private var selectedTool: PhotoEditorTool = .adjust
    
    let project: Project?
    
    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            
            headerView
            
            /// layoutPriority는 상위 레이아웃이 여러 하위 View에 공간을 배분할 때 어떤 View를 우선적으로 고려할지 지정하는 Modifier
            /// 기본값은 0이고, Canvas에는 1을 지정했다
            /// 다만 layoutPriority(1) 자체가 남은 공간을 모두 차지하게 만드는 것은 아니다
            /// 앞에서 적용한 .frame(maxHeight: .infinity)와 함께 사용해 유연한 Canvas 레이아웃을 구성하는 것이다
            /// 고정 영역들의 높이 함계가 화면보다 커지는 경우에는 별도의 대응이 필요해 작은 화면에서도 테스트 필요
            canvasView
                .layoutPriority(1)
            
            historyControlsView
            
            toolPanelView
            
            Divider()
                .overlay(AppColors.divider)
            
            toolBarView
            
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.xs)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background {
            AppColors.background
                .ignoresSafeArea()
        }
        .toolbar(.hidden, for: .navigationBar)
    }
    
}

// MARK: - Components

private extension PhotoEditorView {
    
    var headerView: some View {
        PhotoEditorHeaderView(
            title: project?.name ?? "Photo Editor",
            canExport: false,
            onBack: {
                dismiss()
            },
            onExport: {
                print("Export tapped")
            }
        )
    }
    
    var canvasView: some View {
        PhotoCanvasView {
            print("Select photo tapped")
        }
    }
    
    var historyControlsView: some View {
        PhotoHistoryControlsView(
            canUndo: false,
            canRedo: false,
            canCompare: false,
            onUndo: {
                print("Undo tapped")
            },
            onRedo: {
                print("Redo tapped")
            },
            onCompare: {
                print("Compare tapped")
            }
        )
    }
    
    var toolPanelView: some View {
        PhotoToolPanelView(
            selectedTool: selectedTool,
            hasImage: false
        )
    }
    
    var toolBarView: some View {
        PhotoEditorToolBar(
            selectedTool: selectedTool,
            onToolSelected: { tool in
                selectedTool = tool
            }
        )
    }
    
}

// MARK: - Preview

#Preview("New Project") {
    NavigationStack {
        PhotoEditorView(project: nil)
    }
    .preferredColorScheme(.dark)
}

#Preview("Existing Project") {
    NavigationStack {
        PhotoEditorView(
            project: ProjectMockData.projects.first {
                $0.type == .photo
            }
        )
    }
    .preferredColorScheme(.dark)
}
