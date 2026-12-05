//
//  PhotoEditorView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI
import PhotosUI

struct PhotoEditorView: View {
    
    @Environment(\.dismiss)
    private var dismiss
    
    @State private var selectedTool: PhotoEditorTool = .adjust
    
    /// 사진 선택 화면 표시 여부
    @State private var isPhotoPickerPresented = false
    
    /// 사용자가 선택한 사진
    /// PhotosPickerItem은 실제 이미지 자체가 아니다
    /// 사용자가 선택한 항목의 정보를 제공하고, 해당 미디어 데이터를 불러올 수 있도록 해주는 객체
    @State private var selectedPhotoItem: PhotosPickerItem?
    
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
        .photosPicker(
            /// Binding을 통해 PhotosPicker의 표시 상태 관리
            isPresented: $isPhotoPickerPresented,
            /// 사용자가 사진을 선택하면 해당 항목이 Binding을 통해 전달
            selection: $selectedPhotoItem,
            /// 선택 가능한 유형을 이미지로 제한
            matching: .images
        )
        .onChange(of: selectedPhotoItem) { _, newItem in
            
            guard let newItem else {
                return
            }
            
            print("Photo selected")
            
            print(
                "Supported content types:",
                /// 이 프로퍼티는 선택한 항목에서 지원하는 콘텐츠 유형을 [UTType]으로 제공한다
                /// Uniform Type Identifiers의 약자로, 데이터의 유형을 식별하기 위한 Apple의 타입 시스템
                /// 실제 출력은 타입과 개수는 사진 및 시스템에서 제공하는 표현 방식에 따라 달라질 수 있다
                /// 중요한 것은 supportedContentTypes가 원본 파일의 정확한 확장자나 실제로 전달될 데이터 형식을
                /// 반드시 보장하는 것은 아니라는 점이다
                newItem.supportedContentTypes.map(\.identifier)
            )
            
        }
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
            isPhotoPickerPresented = true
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
