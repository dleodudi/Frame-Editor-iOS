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

    var body: some View {

        VStack(spacing: AppSpacing.lg) {

            Text("Crop Preview")
                .font(AppTypography.title)
                .foregroundStyle(
                    AppColors.primaryText
                )

            previewImage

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
                    cropRect: $cropRect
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

#Preview {

    PhotoCropOverlayPreview()
        .preferredColorScheme(.dark)
    
}
