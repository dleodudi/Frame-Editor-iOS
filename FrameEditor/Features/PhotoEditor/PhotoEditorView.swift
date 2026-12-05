//
//  PhotoEditorView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI
import PhotosUI
import UIKit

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
    
    @State private var originalImage: UIImage?
    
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
        /*.onChange(of: selectedPhotoItem) { _, newItem in
            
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
            
        }*/
        /// onChange + Task의 문제점
        ///     사용자가 마지막으로 선택한 사진은 B인데, 늦게 완료된 Task A가 originalImage를 덮어쓸 수 있다
        ///     이러한 문제는 여러 비동기 작업의 완료 순서에 따라 결과가 달라지는 Race Condition의 한 사례다
        ///     cf) MainActor에서 순차적으로 상태를 수정하더라도 이런 논리적인 경쟁 상태는 발생할 수 있다
        ///         메모리에 동시에 접근하는 Data Race와는 구분해야 한다
        /// task(id:)를 사용하면?
        ///     SwiftUI는 id 값이 변경되면 기존 Task에 취소를 요청하고 새로운 Task를 실행한다
        ///     단, Swift의 Task 취소는 Cooperative Cancellation(협력적 취소) 방식이다
        ///     취소 요청이 들어왔따고 해서 실행중인 모든 코드가 강제로 즉시 종료되는 것은 아니다
        .task(id: selectedPhotoItem) {
            await loadSelectedPhoto()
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
            hasImage: originalImage != nil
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

// MARK: - Photo Loading

private extension PhotoEditorView {
    
    @MainActor
    func loadSelectedPhoto() async {
        
        guard let item = selectedPhotoItem else {
            return
        }
        
        do {
            
            let image = try await PhotoImageLoader.loadImage(
                from: item
            )
            
            try Task.checkCancellation()
            
            originalImage = image
            
            print("Original image updated")
            
        } catch is CancellationError {
            
            print("Photo loading cancelled")
            
        } catch {
            
            guard !Task.isCancelled else {
                return
            }
            
            print(
                "Photo loading failed:",
                error.localizedDescription
            )
            
        }
        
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
