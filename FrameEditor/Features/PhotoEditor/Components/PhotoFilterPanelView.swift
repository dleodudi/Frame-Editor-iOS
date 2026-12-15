//
//  PhotoFilterPanelView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/13/26.
//

import SwiftUI

struct PhotoFilterPanelView: View {
    
    /// 필터 선택은 단순한 변수 변경으로 끝나는 기능이 아니다
    /// ViewModel의 selectFilter()에서 사진 존재 여부 검증, 중복 선택 검증, 편집 상태 변경, 렌더링 요청까지 수행한다
    /// 따라서 UI에서 직접 상태를 수정하는 것보다 ViewModel의 메서드를 통해 사용자 이벤트를 처리하는 것이 현재 구조에 적합하기 떄문에
    /// @Binding 방식이 아닌 값과 Closure 전달 방법으로 했다
    let selectedFilter: PhotoFilter
    
    let thumbnails: [PhotoFilter: UIImage]
    
    let isGeneratingThumbnails: Bool
    
    let thumbnailErrorMessage: String?
    
    let onFilterSelected: (PhotoFilter) -> Void
    
    let onReset: () -> Void
    
    let onRetry: () -> Void
    
    var body: some View {
        
        VStack(spacing: AppSpacing.sm) {
            
            headerView
            
            filterListView
            
            if thumbnailErrorMessage != nil {
                
                thumbnailErrorView
                
            }
            
            resetButton
            
        }
        .padding(AppSpacing.md)
        .frame(maxWidth: .infinity)
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.lg
            )
        )
        
    }
    
}

// MARK: - Components

private extension PhotoFilterPanelView {
    
    var headerView: some View {
        
        /// 현재는 필터가 8개로 고정이기 떄문에 일반 HStack으로 구현했지만
        /// 나중에 필터가 수십개로 는다면 LazyHStack 검토 필요
        /// 단, LazyHStack을 사용한다고 이미지 렌더링이나 썸네일 생성까지 자동으로 최적화되는 것은 아니다.
        /// 썸네일 생성과 캐싱은 별도로 관리해야 한다
        HStack(spacing: AppSpacing.xs) {
            
            Text("Filters")
                .font(AppTypography.headline)
                .foregroundStyle(
                    AppColors.primaryText
                )
            
            Spacer()
            
            if isGeneratingThumbnails {
                
                ProgressView()
                    .controlSize(.small)
                    .tint(AppColors.accent)
                
            }
            
            Text(selectedFilter.title)
                .font(AppTypography.caption)
                .foregroundStyle(
                    AppColors.accent
                )
            
        }
        
    }
    
    var filterListView: some View {
        
        ScrollView(.horizontal) {
            
            HStack(spacing: AppSpacing.sm) {
                
                ForEach(PhotoFilter.allCases) { filter in
                    
                    PhotoFilterOptionView(
                        filter: filter,
                        thumbnail: thumbnails[filter],
                        isSelected: selectedFilter == filter,
                        action: {
                            
                            onFilterSelected(filter)
                            
                        }
                    )
                    
                }
                
            }
            
        }
        .scrollIndicators(.hidden)
        
    }
    
    var resetButton: some View {
        
        Button(action: onReset) {
            
            Text("Reset Filter")
                .font(AppTypography.caption)
                .foregroundStyle(
                    selectedFilter.isIdentity
                        ? AppColors.secondaryText.opacity(0.4)
                        : AppColors.accent
                )
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            
        }
        .buttonStyle(.plain)
        .disabled(selectedFilter.isIdentity)
        
    }
    
    var thumbnailErrorView: some View {

        HStack(spacing: AppSpacing.xs) {

            Image(systemName: "exclamationmark.circle")

            Text("Unable to load previews")

            Spacer()

            Button("Retry", action: onRetry)
                .foregroundStyle(AppColors.accent)
        }
        .font(AppTypography.caption)
        .foregroundStyle(AppColors.secondaryText)
        
    }
    
}

// MARK: - Preview

private struct PhotoFilterPanelPreview: View {

    @State private var selectedFilter: PhotoFilter = .original

    var body: some View {

        PhotoFilterPanelView(
            selectedFilter: selectedFilter,
            thumbnails: [:],
            isGeneratingThumbnails: false,
            thumbnailErrorMessage: nil,
            onFilterSelected: { filter in

                selectedFilter = filter
            },
            onReset: {

                selectedFilter = .original
            },
            onRetry: {}
        )
        .padding(AppSpacing.md)
        .frame(maxWidth: .infinity)
        .background(AppColors.background)
    }
}

#Preview {

    PhotoFilterPanelPreview()
        .preferredColorScheme(.dark)
}
