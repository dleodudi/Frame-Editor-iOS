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
    
    /// 이미지 및 로딩, 오류 상태 관리
    @State private var viewModel = PhotoEditorViewModel()
    
    /// 사진 선택 화면 표시 여부
    @State private var isPhotoPickerPresented = false
    
    /// 사용자가 선택한 사진
    /// PhotosPickerItem은 실제 이미지 자체가 아니다
    /// 사용자가 선택한 항목의 정보를 제공하고, 해당 미디어 데이터를 불러올 수 있도록 해주는 객체
    @State private var selectedPhotoItem: PhotosPickerItem?
    
    /// 마지막으로 로딩을 요청한 항목
    @State private var lastPhotoItem: PhotosPickerItem?
    
    /// 새로운 로딩 작업을 시작하는 식별자
    @State private var loadRequestID = UUID()
    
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
                .disabled(viewModel.isLoading)
            
            Divider()
                .overlay(AppColors.divider)
            
            toolBarView
                .disabled(viewModel.isLoading)
            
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
        /*.task(id: selectedPhotoItem) {
            await loadSelectedPhoto()
        }*/
        /*.task(id: selectedPhotoItem) { [selectedPhotoItem] in

            guard let item = selectedPhotoItem else {
                return
            }

            await viewModel.loadPhoto(from: item)
        }*/
        /// 기존 .task는 ID가 변경될 때 기존 Task를 취소하고 새로운 Task를 실행한다
        /// 동일한 PhotosPickerItem을 다시 선택해서 값이 변경되지 않는다면 새로운 작업이 실행되지 않을 수 있따
        /// 이번에는 사진 선택 상태와 로딩 요청 상태를 분리해서 해결
        /// 이렇게 하면 selectedPhotoItem을 다시 nil로 초기화하기 떄문에 동일한 사진을 선택해도 새로운 값 변경이 발생할 수 있다
        /// 또한 로딩 작업은 loadRequestID를 기준으로 실행되므로 Retry 버튼에서 사진을 다시 선택할 필요도 없다
        ///     - loadRequestID: View에서 Task 재실행
        ///     - activeLoadID: ViewModel에서 최신 로딩 작업 검증
        .onChange(of: selectedPhotoItem) { _, newItem in
            
            guard let newItem else {
                return
            }
            
            lastPhotoItem = newItem
            
            selectedPhotoItem = nil
            
            loadRequestID = UUID()
            
        }
        /// Task의 생명 주기는 View에서 관리하고, 실제 이미지 로딩과 상태 변경은 ViewModel에서 담당하는 구조
        .task(id: loadRequestID) { [lastPhotoItem] in
            
            guard let item = lastPhotoItem else {
                return
            }
            
            await viewModel.loadPhoto(from: item)
            
        }
        .alert(
            "Unable to Load Photo",
            isPresented: isErrorPresented
        ) {
            
            Button("Retry") {
                retryPhotoLoading()
            }
            
            Button("Cancel", role: .cancel) {
                viewModel.clearError()
            }
            
        } message: {
            
            Text(
                viewModel.errorMessage
                ?? "Please try again."
            )
            
        }
        .alert(
            "Unable to Render Photo",
            isPresented: isRenderingErrorPresented
        ) {
            
            Button("Retry") {
                
                viewModel.retryRendering()
                
            }
            
            Button("Cancel", role: .cancel) {
                
                viewModel.clearRenderingError()
                
            }
            
        } message: {
            
            Text(
                viewModel.renderingErrorMessage ?? "Please try again."
            )
            
        }
        .onDisappear {
            
            viewModel.onDisappear()
            
        }
        .onAppear {
            
            viewModel.onAppear()
            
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
    
    var normalCanvasView: some View {
        
        PhotoCanvasView(
            image: viewModel.displayImage,
            isLoading: viewModel.isLoading,
            onSelectPhoto: {
                
                guard !viewModel.isLoading else {
                    return
                }
                
                isPhotoPickerPresented = true
            }
        )
        .overlay(alignment: .topLeading) {
            
            if viewModel.isRendering,
               !viewModel.isLoading {
                
                renderingIndicatorView
                    .padding(AppSpacing.sm)
                    .allowsHitTesting(false)
                
            }
            
        }
        
    }
    
    @ViewBuilder
    var canvasView: some View {
        
        if viewModel.isCropping {
            cropCanvasView
        } else {
            normalCanvasView
        }
        
    }
    
    var cropCanvasView: some View {
        
        PhotoCropCanvasView(
            
            image: viewModel.isCropPreviewUpToDate
                ? viewModel.uncroppedPreviewImage
                :nil,
            
            cropRect: cropRectBinding,
            
            aspectRatio: viewModel.selectedCropAspectRatio,
            
            isPreparing: viewModel.isPreparingCropPreview,
            
            errorMessage: viewModel.cropPreviewErrorMessage,
            
            onRetry: {
                viewModel.retryCropPreviewPreparation()
            }
            
        )
        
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
    
//    var toolPanelView: some View {
//        PhotoToolPanelView(
//            selectedTool: viewModel.selectedTool,
//            hasImage: viewModel.hasImage
//        )
//    }
    
    /*@ViewBuilder
    var toolPanelView: some View {
        
        if viewModel.selectedTool == .adjust,
           viewModel.hasImage {
            
            PhotoAdjustmentPanelView(
                adjustment: viewModel.adjustment,
                onValueChanged: { value, type in
                    
                    viewModel.updateAdjustment(
                        value,
                        for: type
                    )
                    
                },
                onReset: { type in
                    
                    viewModel.resetAdjustment(type)
                    
                },
                onResetAll: {
                    
                    viewModel.resetAllAdjustments()
                    
                }
            )
            
        } else {
            
            PhotoToolPanelView(
                selectedTool: viewModel.selectedTool,
                hasImage: viewModel.hasImage
            )
            
        }
        
    }*/
    
    @ViewBuilder
    var toolPanelView: some View {
        
        if viewModel.isCropping {
            
            cropPanelView
        
        } else if viewModel.hasImage {
            
            switch viewModel.selectedTool {
                
            case .adjust:
                
                adjustmentPanelView
                
            case .filters:
                
                filterPanelView
                
            case .crop:
                
                placeholderPanelView
                
            case .rotate:
                rotatePanelView
                
            }
            
        } else {
            
            placeholderPanelView
            
        }
        
    }
    
    var toolBarView: some View {
        PhotoEditorToolBar(
            selectedTool: viewModel.selectedTool,
            onToolSelected: { tool in
                viewModel.selectTool(tool)
            }
        )
    }
    
    var renderingIndicatorView: some View {
        
        HStack(spacing: AppSpacing.xs) {
            
            ProgressView()
                .controlSize(.small)
                .tint(AppColors.accent)
            
            Text("Rendering...")
                .font(AppTypography.small)
                .foregroundStyle(
                    AppColors.secondaryText
                )
            
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.xs)
        .background(AppColors.card)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.sm
            )
        )
        .accessibilityLabel("Rendering photo")
        
    }
    
    var adjustmentPanelView: some View {

        PhotoAdjustmentPanelView(
            adjustment: viewModel.adjustment,
            onValueChanged: { value, type in

                viewModel.updateAdjustment(
                    value,
                    for: type
                )
            },
            onReset: { type in

                viewModel.resetAdjustment(type)
            },
            onResetAll: {

                viewModel.resetAllAdjustments()
            }
        )
        
    }
    
    var filterPanelView: some View {
        
        PhotoFilterPanelView(
            selectedFilter: viewModel.selectedFilter,
            thumbnails: viewModel.filterThumbnails,
            isGeneratingThumbnails:
                viewModel.isGeneratingThumbnails,
            thumbnailErrorMessage:
                viewModel.thumbnailErrorMessage,
            onFilterSelected: { filter in
                viewModel.selectFilter(filter)
            },
            onReset: {
                viewModel.resetFilter()
            },
            onRetry: {
                viewModel.retryThumbnailGeneration()
            }
        )
        
    }
    
    var placeholderPanelView: some View {

        PhotoToolPanelView(
            selectedTool: viewModel.selectedTool,
            hasImage: viewModel.hasImage
        )
        
    }
    
    var rotatePanelView: some View {
        
        PhotoRotatePanelView(
            transform: viewModel.transform,
            onRotateLeft: {
                viewModel.rotateCounterClockwise()
            },
            onRotateRight: {
                viewModel.rotateClockwise()
            },
            onStraightenChanged: { angle in
                viewModel.updateStraightenAngle(angle)
            },
            onFlipHorizontal: {
                viewModel.toggleHorizontalFlip()
            },
            onFlipVertical: {
                viewModel.toggleVerticalFlip()
            },
            onResetStraighten: {
                viewModel.resetStraighten()
            },
            onResetAll: {
                viewModel.resetRotationAndFlip()
            }
        )
        
    }
    
    var cropPanelView: some View {
        
        PhotoCropPanelView(
            selectedAspectRatio:
                viewModel.selectedCropAspectRatio,
            imageSize:
                viewModel.cropPreviewImageSize ?? .zero,
            canReset:
                viewModel.canResetCrop,
            canApply:
                viewModel.canApplyCrop,
            canSelectAspectRatio:
                viewModel.canInteractWithCrop,
            onAspectRatioSelected: { aspectRatio in
                viewModel.selectCropAspectRatio(
                    aspectRatio
                )
            },
            onReset:
                viewModel.resetCrop,
            onCancel:
                viewModel.cancelCrop,
            onApply:
                viewModel.applyCrop
        )
        
    }
    
}

// MARK: - Error Handling

private extension PhotoEditorView {
    
    /// 별도의 @State를 만들지 않는 이유는 이미 ViewModel에 오류 상태가 존재하기 떄문에
    /// 별도의 Bool 상태를 추가하면 두 상태를 항상 일치시키는 코드가 필요해진다
    /// 그래서 기존 오류 상태로부터 Alert 표시 여부를 계산하는 Binding을 사용했다
    /// 이러한 설계는 Single Source of Truth(단일 진실 공급원) 원칙과 관련있다
    var isErrorPresented: Binding<Bool> {
        
        /// Binding은 외부 상태에 대한 읽기와 쓰기를 연결하는 타입
        Binding(
            get: {
                /// 값 읽기
                viewModel.errorMessage != nil
            },
            set: { isPresented in
                
                /// 값 변경 처리
                /// ViewModel의 errorMessage는 private(set)이므로 View에서 직접 수정할 수 없다
                /// 따라서 Custom Binding의 setter에서는 다음 메서드를 호출한다
                /// 이렇게 하면 ViewModel의 캡슐화도 유지할 수 있다
                if !isPresented {
                    viewModel.clearError()
                }
                
            }
        )
        
    }
    
    var isRenderingErrorPresented: Binding<Bool> {
        
        Binding(
            get: {
                
                viewModel.renderingErrorMessage != nil
                && viewModel.errorMessage == nil
                && !viewModel.isLoading
                
            },
            set: { isPresented in
                
                if !isPresented {
                    
                    viewModel.clearRenderingError()
                    
                }
                
            }
        )
        
    }
    
    var cropRectBinding: Binding<PhotoCropRect> {
        
        Binding(
            get: {
                viewModel.draftCropRect
            },
            set: { newValue in
                viewModel.updateDraftCropRect(newValue)
            }
        )
        
    }
    
    func retryPhotoLoading() {
        
        guard lastPhotoItem != nil,
              !viewModel.isLoading else {
            return
        }
        
        viewModel.clearError()
        
        loadRequestID = UUID()
        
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
