//
//  PhotoCropCanvasView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/28/26.
//

import SwiftUI
import UIKit

struct PhotoCropCanvasView: View {
    
    // MARK: - Properties
    
    /// Crop을 제외한 편집 이미지
    let image: UIImage?
    
    /// Crop Preview 준비 상태
    let isPreparing: Bool
    
    /// Crop Preview 생성 오류
    let errorMessage: String?
    
    /// Preview 생성 재시도
    let onRetry: () -> Void
    
    // MARK: - Body
    
    var body: some View {
        
        Group {
            
            if isPreparing {
                
                loadingView
                
            } else if let errorMessage {
                
                errorView(message: errorMessage)
                
            } else if let image {
                
                imageContentView(image: image)
                
            } else {
                
                emptyView
                
            }
            
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.lg
            )
        )
        
    }
    
}

// MARK: - Image Content

private extension PhotoCropCanvasView {
    
    func imageContentView(
        image: UIImage
    ) -> some View {
        
        VStack(spacing: AppSpacing.xs) {
            
            imageHeaderView
            
            imagePreviewView(image: image)
                .layoutPriority(1)
            
            resolutionView(image: image)
            
        }
        .padding(AppSpacing.sm)
        
    }
    
    var imageHeaderView: some View {
        
        HStack(spacing: AppSpacing.xs) {
            
            Image(systemName: "crop")
                .font(
                    .system(
                        size: 14,
                        weight: .medium
                    )
                )
                .foregroundStyle(AppColors.accent)
            
            Text("Crop Preview")
                .font(AppTypography.caption)
                .foregroundStyle(
                    AppColors.secondaryText
                )
            
            Spacer()
            
        }
        .frame(height: 44)
        
    }
    
    func imagePreviewView(
        image: UIImage
    ) -> some View {

        GeometryReader { geometry in

            /// 1. Crop Handle 표시 공간 확보
            let handleInset: CGFloat = 22

            /// 2. 실제 이미지 배치에 사용할 영역
            let availableSize = CGSize(
                width: max(
                    0,
                    geometry.size.width - handleInset * 2
                ),
                height: max(
                    0,
                    geometry.size.height - handleInset * 2
                )
            )

            /// 3. Aspect Fit 영역 계산
            let imageRect = PhotoCanvasLayout.aspectFitRect(
                imageSize: image.size,
                in: availableSize
            )

            if !imageRect.isEmpty {

                /// 4. 이미지와 Crop Overlay가 공유할 영역
                ZStack {

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: imageRect.width,
                            height: imageRect.height
                        )
                        .accessibilityLabel("Crop Preview Image")

                    // TODO: PhotoCropOverlayView 연결
                    
                }
                .frame(
                    width: imageRect.width,
                    height: imageRect.height
                )

                /// 5. Canvas 내부 중앙 정렬
                .position(
                    x: handleInset + imageRect.midX,
                    y: handleInset + imageRect.midY
                )
                
            }
            
        }
        
    }
    
    func resolutionView(
        image: UIImage
    ) -> some View {

        let width = Int(
            image.size.width * image.scale
        )

        let height = Int(
            image.size.height * image.scale
        )

        return Text("\(width) x \(height)")
            .font(AppTypography.caption)
            .foregroundStyle(
                AppColors.secondaryText
            )
            .monospacedDigit()
        
    }
    
}

// MARK: - Loading

private extension PhotoCropCanvasView {

    var loadingView: some View {

        VStack(spacing: AppSpacing.md) {

            ProgressView()
                .controlSize(.large)
                .tint(AppColors.accent)

            Text("Preparing Crop Preview")
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.primaryText)

            Text("Preparing your photo for cropping.")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center)
            
        }
        .padding(AppSpacing.lg)
        .accessibilityElement(children: .combine)
        
    }
    
}

// MARK: - Error

private extension PhotoCropCanvasView {
    
    func errorView(message: String) -> some View {
        
        VStack(spacing: AppSpacing.md) {
            
            Image(systemName: "exclamationmark.triangle")
                .font(
                    .system(
                        size: 36,
                        weight: .light
                    )
                )
                .foregroundStyle(
                    AppColors.secondaryText
                )
            
            Text("Unable to Prepare Preview")
                .font(AppTypography.headline)
                .foregroundStyle(
                    AppColors.primaryText
                )
            
            Text(message)
                .font(AppTypography.caption)
                .foregroundStyle(
                    AppColors.secondaryText
                )
                .multilineTextAlignment(.center)
                .lineLimit(3)
            
            retryButton
            
        }
        .padding(AppSpacing.lg)
        
    }
    
    var retryButton: some View {
        
        Button(action: onRetry) {
            
            HStack(spacing: AppSpacing.xs) {
                
                Image(systemName: "arrow.clockwise")
                    .font(
                        .system(
                            size: 14,
                            weight: .semibold
                        )
                    )
                
                Text("Retry")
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
    
}

// MARK: - Empty

private extension PhotoCropCanvasView {

    var emptyView: some View {

        VStack(spacing: AppSpacing.md) {

            Image(systemName: "crop")
                .font(
                    .system(
                        size: 40,
                        weight: .light
                    )
                )
                .foregroundStyle(
                    AppColors.secondaryText
                )

            Text("No Crop Preview")
                .font(AppTypography.headline)
                .foregroundStyle(
                    AppColors.primaryText
                )

            Text("Crop preview is not available.")
                .font(AppTypography.caption)
                .foregroundStyle(
                    AppColors.secondaryText
                )
                .multilineTextAlignment(.center)
            
        }
        .padding(AppSpacing.lg)
        
    }
    
}

// MARK: - Preview Helpers

#if DEBUG

private enum PhotoCropCanvasPreviewImage {

    static func make(
        size: CGSize
    ) -> UIImage {

        let format = UIGraphicsImageRendererFormat()

        format.scale = 1

        let renderer = UIGraphicsImageRenderer(
            size: size,
            format: format
        )

        return renderer.image { context in

            let cgContext = context.cgContext

            let width = size.width

            let height = size.height

            // Background
            cgContext.setFillColor(
                UIColor.systemIndigo.cgColor
            )

            cgContext.fill(
                CGRect(origin: .zero, size: size)
            )

            // Top Left
            cgContext.setFillColor(
                UIColor.systemPink.cgColor
            )

            cgContext.fill(
                CGRect(
                    x: 0,
                    y: 0,
                    width: width / 2,
                    height: height / 2
                )
            )

            // Top Right
            cgContext.setFillColor(
                UIColor.systemOrange.cgColor
            )

            cgContext.fill(
                CGRect(
                    x: width / 2,
                    y: 0,
                    width: width / 2,
                    height: height / 2
                )
            )

            // Bottom Left
            cgContext.setFillColor(
                UIColor.systemTeal.cgColor
            )

            cgContext.fill(
                CGRect(
                    x: 0,
                    y: height / 2,
                    width: width / 2,
                    height: height / 2
                )
            )

            // Center Circle
            let diameter = min(width, height) * 0.3

            cgContext.setFillColor(
                UIColor.white.cgColor
            )

            cgContext.fillEllipse(
                in: CGRect(
                    x: (width - diameter) / 2,
                    y: (height - diameter) / 2,
                    width: diameter,
                    height: diameter
                )
            )
            
        }
        
    }
    
}

#endif

#if DEBUG

#Preview("Landscape") {

    PhotoCropCanvasView(
        image: PhotoCropCanvasPreviewImage.make(
            size: CGSize(
                width: 400,
                height: 300
            )
        ),
        isPreparing: false,
        errorMessage: nil,
        onRetry: {}
    )
    .frame(height: 400)
    .padding(AppSpacing.md)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
    
}

#endif

#if DEBUG

#Preview("Portrait") {

    PhotoCropCanvasView(
        image: PhotoCropCanvasPreviewImage.make(
            size: CGSize(
                width: 300,
                height: 400
            )
        ),
        isPreparing: false,
        errorMessage: nil,
        onRetry: {}
    )
    .frame(height: 400)
    .padding(AppSpacing.md)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
    
}

#endif

#if DEBUG

#Preview("Square") {

    PhotoCropCanvasView(
        image: PhotoCropCanvasPreviewImage.make(
            size: CGSize(
                width: 400,
                height: 400
            )
        ),
        isPreparing: false,
        errorMessage: nil,
        onRetry: {}
    )
    .frame(height: 400)
    .padding(AppSpacing.md)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
    
}

#endif

#Preview("Loading") {

    PhotoCropCanvasView(
        image: nil,
        isPreparing: true,
        errorMessage: nil,
        onRetry: {}
    )
    .frame(height: 400)
    .padding(AppSpacing.md)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
    
}

#Preview("Error") {

    PhotoCropCanvasView(
        image: nil,
        isPreparing: false,
        errorMessage: "Failed to render crop preview.",
        onRetry: {
            print("Retry tapped")
        }
    )
    .frame(height: 400)
    .padding(AppSpacing.md)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
    
}

#Preview("Empty") {

    PhotoCropCanvasView(
        image: nil,
        isPreparing: false,
        errorMessage: nil,
        onRetry: {}
    )
    .frame(height: 400)
    .padding(AppSpacing.md)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
    
}
