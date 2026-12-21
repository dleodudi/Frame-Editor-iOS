//
//  PhotoCropOverlayView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/19/26.
//

import SwiftUI

struct PhotoCropOverlayView: View {
    
    // MARK: - Properties
    
    @Binding var cropRect: PhotoCropRect
    
    /// 현재 선택된 Crop 비율
    var aspectRatio: PhotoCropAspectRatio = .free
    
    /// Gesture 시작 시점의 Crop 영역
    @GestureState private var gestureStartRect: PhotoCropRect? = nil
    
    /// Overlay 내부의 고정 좌표계
    @Namespace private var cropCoordinateSpace
    
    private let minimumCropSize: CGFloat = 44
    
    // MARK: - Body
    
    var body: some View {
        
        GeometryReader { geometry in
            
            let size = geometry.size
            
            let rect = PhotoCropInteraction.screenRect(
                from: cropRect,
                in: size
            )
            
            ZStack(alignment: .topLeading) {
                
                maskView(rect: rect)
                
                selectionView(
                    rect: rect,
                    size: size
                )
                
                handlesView(
                    rect: rect,
                    size: size
                )
                
            }
            .frame(
                width: size.width,
                height: size.height
            )
            .coordinateSpace(
                name: cropCoordinateSpace
            )
            
        }
        
    }
}

// MARK: - Mask

private extension PhotoCropOverlayView {

    func maskView(
        rect: CGRect
    ) -> some View {

        PhotoCropMaskView(
            cropRect: rect
        )
        
    }
    
}

// MARK: - Selection

private extension PhotoCropOverlayView {

    func selectionView(
        rect: CGRect,
        size: CGSize
    ) -> some View {

        Rectangle()
            .fill(Color.clear)
            .overlay {

                PhotoCropGridView()
            }
            .overlay {

                Rectangle()
                    .strokeBorder(
                        Color.white,
                        lineWidth: 1
                    )
                    .allowsHitTesting(false)
            }
            .frame(
                width: rect.width,
                height: rect.height
            )
            .contentShape(Rectangle())
            .position(
                x: rect.midX,
                y: rect.midY
            )
            .gesture(
                moveGesture(in: size)
            )
        
    }
    
}

// MARK: - Handles

private extension PhotoCropOverlayView {

    func handlesView(
        rect: CGRect,
        size: CGSize
    ) -> some View {

        ForEach(
            PhotoCropHandle.allCases,
            id: \.self
        ) { handle in

            PhotoCropHandleView(
                handle: handle
            )
            .position(
                handle.position(in: rect)
            )
            .gesture(
                resizeGesture(
                    handle: handle,
                    in: size
                )
            )
            
        }
        
    }
    
}

// MARK: - Move Gesture

private extension PhotoCropOverlayView {

    func moveGesture(
        in size: CGSize
    ) -> some Gesture {

        DragGesture(
            minimumDistance: 0,
            coordinateSpace: .named(
                cropCoordinateSpace
            )
        )
        .updating($gestureStartRect) {
            _, startRect, _ in

            if startRect == nil {
                startRect = cropRect
            }
        }
        .onChanged { value in

            let startRect =
                gestureStartRect ?? cropRect

            cropRect = PhotoCropInteraction.move(
                startRect,
                translation: value.translation,
                in: size
            )
            
        }
        
    }
    
}

// MARK: - Resize Gesture

private extension PhotoCropOverlayView {

    func resizeGesture(
        handle: PhotoCropHandle,
        in size: CGSize
    ) -> some Gesture {

        DragGesture(
            minimumDistance: 0,
            coordinateSpace: .named(
                cropCoordinateSpace
            )
        )
        .updating($gestureStartRect) {
            _, startRect, _ in

            if startRect == nil {
                startRect = cropRect
            }
        }
        .onChanged { value in

            let startRect =
                gestureStartRect ?? cropRect

            cropRect = PhotoCropInteraction.resize(
                startRect,
                handle: handle,
                translation: value.translation,
                in: size,
                aspectRatio: aspectRatio,
                minimumSize: minimumCropSize
            )
            
        }
        
    }
    
}

// MARK: - Preview

private struct PhotoCropOverlayPreview: View {

    @State private var cropRect = PhotoCropRect(
        x: 0.1,
        y: 0.1,
        width: 0.8,
        height: 0.8
    )
    
    @State private var selectedAspectRatio: PhotoCropAspectRatio = .free
    
    @State private var previewImageSize: CGSize = .zero

    var body: some View {

        VStack(spacing: AppSpacing.lg) {

            Text("Crop Preview")
                .font(AppTypography.title)
                .foregroundStyle(
                    AppColors.primaryText
                )

            previewImage

            aspectRatioSelector
            
            cropInfoView

            Button {

                cropRect = PhotoCropRect(
                    x: 0.1,
                    y: 0.1,
                    width: 0.8,
                    height: 0.8
                )

            } label: {

                Text("Reset Crop")
                    .font(AppTypography.headline)
                    .foregroundStyle(
                        AppColors.accent
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity)
        .background(AppColors.background)
    }
    
}

private extension PhotoCropOverlayPreview {
    
    var previewImage: some View {
        
        GeometryReader { geometry in
            
            ZStack {
                
                LinearGradient(
                    colors: [
                        .blue,
                        .purple,
                        .orange
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                Image(systemName: "mountain.2.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(
                        Color.white.opacity(0.7)
                    )
                    .padding(AppSpacing.xxl)
                
                PhotoCropOverlayView(
                    cropRect: $cropRect,
                    aspectRatio: selectedAspectRatio
                )
                
            }
            .onAppear {
                previewImageSize = geometry.size
            }
            .onChange(of: geometry.size) { _, newSize in
                
                previewImageSize = newSize
                
                cropRect =
                PhotoCropAspectRatioCalculator.apply(
                    selectedAspectRatio,
                    to: cropRect,
                    in: newSize
                )
                
            }
            
        }
        .aspectRatio(
            3.0 / 4.0,
            contentMode: .fit
        )
        
    }
    
}

private extension PhotoCropOverlayPreview {

    var cropInfoView: some View {

        VStack(spacing: AppSpacing.xs) {

            HStack {

                valueView(
                    title: "X",
                    value: cropRect.x
                )

                valueView(
                    title: "Y",
                    value: cropRect.y
                )
            }

            HStack {

                valueView(
                    title: "Width",
                    value: cropRect.width
                )

                valueView(
                    title: "Height",
                    value: cropRect.height
                )
            }
            
            Divider()
            
            HStack {
                
                Text("Actual Ratio")
                    .font(AppTypography.caption)
                    .foregroundStyle(
                        AppColors.secondaryText
                    )
                
                Spacer()
                
                Text(displayAspectRatio)
                    .font(AppTypography.headline)
                    .foregroundStyle(
                        AppColors.accent
                    )
                    .monospacedDigit()
                
            }
            
        }
        .padding(AppSpacing.md)
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.md
            )
        )
        
    }

    func valueView(
        title: String,
        value: Double
    ) -> some View {

        VStack(spacing: AppSpacing.xxs) {

            Text(title)
                .font(AppTypography.caption)
                .foregroundStyle(
                    AppColors.secondaryText
                )

            Text(
                String(
                    format: "%.3f",
                    value
                )
            )
            .font(AppTypography.headline)
            .foregroundStyle(
                AppColors.primaryText
            )
            .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
        
    }
    
}

// MARK: - Aspect Ratio Preview

private extension PhotoCropOverlayPreview {

    var aspectRatioSelector: some View {

        ScrollView(
            .horizontal,
            showsIndicators: false
        ) {

            HStack(spacing: AppSpacing.xs) {

                ForEach(
                    PhotoCropAspectRatio.allCases
                ) { aspectRatio in

                    Button {
                        selectAspectRatio(aspectRatio)
                    } label: {

                        Text(aspectRatio.title)
                            .font(AppTypography.caption)
                            .foregroundStyle(
                                selectedAspectRatio == aspectRatio
                                    ? AppColors.accent
                                    : AppColors.secondaryText
                            )
                            .padding(
                                .horizontal,
                                AppSpacing.md
                            )
                            .padding(
                                .vertical,
                                AppSpacing.sm
                            )
                            .background(
                                selectedAspectRatio == aspectRatio
                                    ? AppColors.accent.opacity(0.15)
                                    : AppColors.card
                            )
                            .clipShape(
                                RoundedRectangle(
                                    cornerRadius: AppRadius.sm
                                )
                            )
                        
                    }
                    .buttonStyle(.plain)
                    
                }
                
            }
            
        }
        
    }
    
    func selectAspectRatio(
        _ aspectRatio: PhotoCropAspectRatio
    ) {

        guard previewImageSize.width > 0,
              previewImageSize.height > 0,
              selectedAspectRatio != aspectRatio
        else {
            return
        }

        cropRect = PhotoCropAspectRatioCalculator.apply(
            aspectRatio,
            to: cropRect,
            in: previewImageSize
        )

        selectedAspectRatio = aspectRatio
        
    }

    func resetCrop() {

        selectedAspectRatio = .free

        cropRect = PhotoCropRect(
            x: 0.1,
            y: 0.1,
            width: 0.8,
            height: 0.8
        )
        
    }
    
    var displayAspectRatio: String {

        let rect = PhotoCropInteraction.screenRect(
            from: cropRect,
            in: previewImageSize
        )

        guard rect.width.isFinite,
              rect.height.isFinite,
              rect.width > 0,
              rect.height > 0 else {
            return "-"
        }

        return String(
            format: "%.4f",
            rect.width / rect.height
        )
        
    }
    
}

#Preview {

    PhotoCropOverlayPreview()
        .preferredColorScheme(.dark)
    
}
