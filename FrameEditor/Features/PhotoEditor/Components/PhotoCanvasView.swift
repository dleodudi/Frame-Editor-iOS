//
//  PhotoCanvasView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct PhotoCanvasView: View {
    
    /// 이미지가 아직 선택되지 않은 상태를 표현하기 위해 Optional 사용
    /// @State를 사용하지 않은 이유는 이미지의 실제 상태는 PhotoEditorViewModel이 소유하고 있기 떄문이다
    /// PhotoCanvasView에서 또 다른 이미지 상태를 관리하면 데이터의 관리 주체가 여러 개로 나뉠 수 있다
    ///     - PhotoEditorViewModel: 이미지 상태 소유 및 변경
    ///     - PhotoEditorView: 이미지 전달
    ///     - PhotoCanvasView: 이미지 표시
    ///     - PhotoImageLoader: 이미지 데이터 로딩
    /// PhotoCanvasView는 외부에서 전달받은 데이터를 표시하는 컴포넌트이므로 let 프로퍼티만으로 충분하다
    /// ViewModel이 변경되면 SwiftUI가 관련 View를 다시 평가하고 새로운 이미지 값을 전달하게 된다
    let image: UIImage?
    
    let isLoading: Bool
    
    let onSelectPhoto: () -> Void
    
    var body: some View {
        /// Group을 사용했기 때문에 두 분기에 공통적인 Modifier를 외부에 적용할 수 있다
        /// 별도로 각각의 View에 동일한 스타일을 작성할 필요가 없다
        Group {
            if let image {
                imageContentView(image: image)
            } else {
                emptyView
            }
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .disabled(isLoading)
        .overlay {
            if isLoading {
                PhotoLoadingView()
            }
        }
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.lg
            )
        )
    }
    
}

// MARK: - Components

private extension PhotoCanvasView {
    
    var emptyView: some View {
        VStack(spacing: AppSpacing.md) {
            
            Image(systemName: "photo.badge.plus")
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(AppColors.accent)
            
            VStack(spacing: AppSpacing.xs) {
                
                Text("Add a Photo")
                    .font(AppTypography.sectionTitle)
                    .foregroundStyle(AppColors.primaryText)
                
                Text("Choose a photo to start editings.")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
                
            }
            
            selectPhotoButton
            
        }
        .padding(AppSpacing.lg)
    }
    
    var selectPhotoButton: some View {
        Button(action: onSelectPhoto) {
            
            HStack(spacing: AppSpacing.xs) {
                
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .semibold))
                
                Text("Select Photo")
                    .font(AppTypography.headline)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, AppSpacing.lg)
            .frame(height: 44)
            .background(AppColors.primaryGradient)
            .clipShape(
                RoundedRectangle(
                    cornerRadius: AppRadius.md
                )
            )
            
        }
        .buttonStyle(.plain)
    }
    
    func imageContentView(image: UIImage) -> some View {
        
        VStack(spacing: AppSpacing.xs) {
            
            imageHeaderView
            
            imagePreviewView(image: image)
                .layoutPriority(1)
            
            resolutionView(image: image)
            
        }
        .padding(AppSpacing.sm)
        
    }
    
    var imageHeaderView: some View {
        HStack {
            
            Spacer()
            
            replacePhotoButton
            
        }
    }
    
    var replacePhotoButton: some View {
        Button(action: onSelectPhoto) {
            
            Image(systemName: "photo.badge.plus")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 44, height: 44)
                .background(AppColors.card)
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: AppRadius.md
                    )
                )
            
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Replace Photo")
    }
    
    func imagePreviewView(image: UIImage) -> some View {
        
        /// GeometryReader: 부모 레이아웃으로부터 할당받은 영역의 크기와 좌표 정보를 확인할 수 있는 컨테이너 View
        /// GeometryReader를 사용하면 이미지가 표시될 영역의 크기를 명시적으로 활용할 수 있다
        /// Crop, 확대/축소, 드래그, 이미지 좌표 변환 등을 구현할 예정이므로 사용
        /// cf) GeometryReader는 일반적으로 부모가 제공하는 공간을 최대한 사용하려는 특성이 있다
        ///     따라서 무분별하게 사용하면 다른 View의 크기나 배치에 영향을 줄 수 있다
        ///     GeometryReader를 전체 편집 화면에 적용하지 않고 이미지 Preview 영역에만 적용한 것도 이러한 레이아웃 영향을
        ///     제한하기 위함이다
        GeometryReader { geometry in
            
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height
                )
                .accessibilityLabel("Photo Preview")
            
        }
        .clipped()
        
    }
    
    func resolutionView(image: UIImage) -> some View {
        
        /// * Point(pt): iOS에서 UI 레이아웃을 표현하는 논리적인 단위
        /// * Pixel(px): 실제 이미지 또는 디스플레이를 구성하는 픽셀 단위
        /// * Scale: Point와 Pixel 사이의 배율
        /// UIImage의 size는 Point 단위로 제공
        /// 현재 UIImage(data:)로 불러온 사진은 일반적으로 Scale이 1.0이지만 다양한 UIImage 생성 방식에 대응하기 위해 Scale을 함께 계산
        let width = Int(image.size.width * image.scale)
        
        let height = Int(image.size.height * image.scale)
        
        return Text("\(width) x \(height)")
            .font(AppTypography.caption)
            .foregroundStyle(AppColors.secondaryText)
            .monospacedDigit()
        
    }
    
}

// MARK: - Preview

#Preview("Empty") {
    PhotoCanvasView(
        image: nil,
        isLoading: false,
        onSelectPhoto: {}
    )
    .frame(height: 400)
    .padding(AppSpacing.md)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}

#Preview("Image") {
    PhotoCanvasView(
        image: UIImage(systemName: "photo"),
        isLoading: false,
        onSelectPhoto: {}
    )
    .frame(height: 400)
    .padding(AppSpacing.md)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}

#Preview("Loading") {
    PhotoCanvasView(
        image: nil,
        isLoading: true,
        onSelectPhoto: {}
    )
    .frame(height: 400)
    .padding(AppSpacing.md)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
