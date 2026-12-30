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
    
    /// 현재 Crop 편집 영역
    @Binding var cropRect: PhotoCropRect
    
    /// 현재 선택된 Crop 비율
    /// - Crop Canvas 내부에서 직접 변경하지 않는다
    /// - 이후 PhotoCropPanelView에서 비율을 선택하면 ViewModel이 해당 상태를 변경하고
    ///   변경된 값이 Canvas로 다시 전달되는 구조기 때문에 Binding이 필요하지 않음
    let aspectRatio: PhotoCropAspectRatio
    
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
            // let handleInset: CGFloat = 22
            let handleInset = PhotoCropHandleView.requiredInset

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
                        .allowsHitTesting(false)

                    PhotoCropOverlayView(
                        cropRect: $cropRect,
                        aspectRatio: aspectRatio
                    )
                    .frame(
                        width: imageRect.width,
                        height: imageRect.height
                    )
                    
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
        cropRect: .constant(.identity),
        aspectRatio: .free,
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
        cropRect: .constant(.identity),
        aspectRatio: .free,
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
        cropRect: .constant(.identity),
        aspectRatio: .free,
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
        cropRect: .constant(.identity),
        aspectRatio: .free,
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
        cropRect: .constant(.identity),
        aspectRatio: .free,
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
        cropRect: .constant(.identity),
        aspectRatio: .free,
        isPreparing: false,
        errorMessage: nil,
        onRetry: {}
    )
    .frame(height: 400)
    .padding(AppSpacing.md)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
    
}

#if DEBUG

private struct InteractiveCropCanvasPreview: View {

    // MARK: - Properties

    let image: UIImage

    @State private var session = PhotoCropSession()

    @State private var appliedCropRect: PhotoCropRect = .identity

    @State private var lastAction = "None"

    // MARK: - Body

    var body: some View {

        VStack(spacing: AppSpacing.sm) {

            PhotoCropCanvasView(
                image: image,
                cropRect: cropRectBinding,
                aspectRatio: session.selectedAspectRatio,
                isPreparing: false,
                errorMessage: nil,
                onRetry: {}
            )
            .layoutPriority(1)

            debugInfoView

            PhotoCropPanelView(
                selectedAspectRatio: session.selectedAspectRatio,
                imageSize: image.size,
                canReset: session.canReset,
                canApply: session.canApply,

                onAspectRatioSelected: { aspectRatio in

                    session.selectAspectRatio(
                        aspectRatio,
                        in: image.size
                    )

                    lastAction = "Aspect Ratio"
                },

                onReset: {

                    session.reset()

                    lastAction = "Reset"
                },

                onCancel: {

                    session = PhotoCropSession(
                        cropRect: appliedCropRect
                    )

                    lastAction = "Cancel"
                },

                onApply: {

                    appliedCropRect = session.draftCropRect

                    session = PhotoCropSession(
                        cropRect: appliedCropRect
                    )

                    lastAction = "Apply"
                    
                }
                
            )
            
        }
        .padding(AppSpacing.md)
        .background(AppColors.background)
        .preferredColorScheme(.dark)
        
    }
    
}

private extension InteractiveCropCanvasPreview {

    var cropRectBinding: Binding<PhotoCropRect> {

        Binding(
            get: {
                session.draftCropRect
            },
            set: { newValue in
                session.updateCropRect(newValue)
            }
        )
        
    }
    
    var debugInfoView: some View {

        let rect = session.draftCropRect

        return VStack(
            alignment: .leading,
            spacing: AppSpacing.xxs
        ) {

            HStack {

                Text(
                    String(
                        format: "X: %.3f  Y: %.3f",
                        rect.x,
                        rect.y
                    )
                )

                Spacer()

                Text(
                    String(
                        format: "W: %.3f  H: %.3f",
                        rect.width,
                        rect.height
                    )
                )
                
            }

            HStack {

                Text(
                    "Aspect Ratio: \(session.selectedAspectRatio.title)"
                )

                Spacer()

                Text(
                    "Changed: \(session.hasChanges ? "Yes" : "No")"
                )
                
            }

            Text("Last Action: \(lastAction)")
            
        }
        .font(AppTypography.small)
        .foregroundStyle(AppColors.secondaryText)
        .monospacedDigit()
        .padding(AppSpacing.sm)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background(AppColors.card)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.md
            )
        )
        
    }
    
}

#endif

#if DEBUG

#Preview("Interactive - Landscape") {

    InteractiveCropCanvasPreview(
        image: PhotoCropCanvasPreviewImage.make(
            size: CGSize(
                width: 400,
                height: 300
            )
        )
    )
    
}

#Preview("Interactive - Portrait") {

    InteractiveCropCanvasPreview(
        image: PhotoCropCanvasPreviewImage.make(
            size: CGSize(
                width: 300,
                height: 400
            )
        )
    )
    
}

#Preview("Interactive - Square") {

    InteractiveCropCanvasPreview(
        image: PhotoCropCanvasPreviewImage.make(
            size: CGSize(
                width: 400,
                height: 400
            )
        )
    )
    
}

#endif
