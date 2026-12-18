//
//  PhotoRotatePanelView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/18/26.
//

import SwiftUI

struct PhotoRotatePanelView: View {
    
    let transform: PhotoTransform
    
    let onRotateLeft: () -> Void
    let onRotateRight: () -> Void
    
    let onStraightenChanged: (Double) -> Void
    
    let onFlipHorizontal: () -> Void
    let onFlipVertical: () -> Void
    
    let onResetStraighten: () -> Void
    let onResetAll: () -> Void
    
    var body: some View {
        
        VStack(spacing: AppSpacing.sm) {
            
            headerView
            
            straightenView
            
            rotationOptionsView
            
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

// MARK: - Header

private extension PhotoRotatePanelView {
    
    var hasRotationEdits: Bool {
        
        transform.hasRotation || transform.hasFlip
    }
    
    var headerView: some View {
        
        HStack(spacing: AppSpacing.xs) {
            
            Text("Rotate")
                .font(AppTypography.headline)
                .foregroundStyle(
                    AppColors.primaryText
                )
            
            Spacer()
            
            // Text("\(transform.rotation.degrees)°")
            // Text("\(transform.displayRotationDegrees)°")
            Text(
                String(
                    format: "%.0f°",
                    transform.displayRotationDegrees
                )
            )
            .font(AppTypography.caption)
            .foregroundStyle(
                AppColors.secondaryText
            )
            .monospacedDigit()
            
            Button(action: onResetAll) {
                
                Text("Reset All")
                    .font(AppTypography.caption)
                    .foregroundStyle(
                        hasRotationEdits
                            ? AppColors.accent
                            : AppColors.secondaryText.opacity(0.4)
                    )
                    .frame(minHeight: 44)
                
            }
            .buttonStyle(.plain)
            .disabled(!hasRotationEdits)
            
        }
        
    }
    
}

// MARK: - Straighten

private extension PhotoRotatePanelView {
    
    var straightenBinding: Binding<Double> {
        
        Binding(
            get: {
                // transform.straightenAngle
                transform.displayStraightenAngle
            },
            set: {
                onStraightenChanged($0)
            }
        )
        
    }
    
    var straightenView: some View {
        
        VStack(spacing: AppSpacing.xs) {
            
            HStack {
                
                Text("Straighten")
                    .font(AppTypography.body)
                    .foregroundStyle(
                        AppColors.primaryText
                    )
                
                Spacer()
                
                Text(
                    String(
                        format: "%.1f°",
                        // transform.straightenAngle
                        transform.displayStraightenAngle
                    )
                )
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.accent)
                .monospacedDigit()
                
                Button(action: onResetStraighten) {
                    
                    Image(
                        systemName: "arrow.counterclockwise"
                    )
                    .font(.system(size: 14))
                    .foregroundStyle(
                        transform.straightenAngle != 0
                            ? AppColors.accent
                            : AppColors.secondaryText.opacity(0.4)
                    )
                    .frame(width: 44, height: 44)
                    
                }
                .buttonStyle(.plain)
                .disabled(
                    transform.straightenAngle == 0
                )
                .accessibilityLabel(
                    "Reset straighten angle"
                )
                
            }
            
            Slider(
                /// Slider는 Binding<Double>을 요구하지만, transform.straightenAngle을 View에서 직접 수정하게 만들면
                /// ViewModel의 렌더링 요청 로직을 우회할 수 있다
                /// 그래서 Custom Binding이용해 값을 읽 동작과 변경하는 동작을 구분했다
                /// View는 상태를 표시하고 사용자 입력을 전달하는 역할만 수행한다
                /// 실제 상태 변경과 렌더링 여부는 ViewModel이 결정하는 구조다
                value: straightenBinding,
                in: PhotoTransform.straightenRange,
                step: 0.5
            )
            .tint(AppColors.accent)
            .accessibilityLabel("Straighten angle")
            
            /*HStack {
                
                Text("-45°")
                
                Spacer()
                
                Text("0°")
                
                Spacer()
                
                Text("45°")
                
            }*/
            HStack {
                Text(
                    String(
                        format: "%.0f°",
                        PhotoTransform.straightenRange.lowerBound
                    )
                )

                Spacer()

                Text("0°")

                Spacer()

                Text(
                    String(
                        format: "%.0f°",
                        PhotoTransform.straightenRange.upperBound
                    )
                )
            }
            .font(AppTypography.small)
            .foregroundStyle(
                AppColors.secondaryText
            )
            
        }
        
    }
    
}

// MARK: - Rotation Options

private extension PhotoRotatePanelView {
    
    var rotationOptionsView: some View {
        
        HStack(spacing: AppSpacing.xs) {
            
            PhotoRotateOptionView(
                title: "Left",
                iconName: "rotate.left",
                isSelected: false,
                action: onRotateLeft
            )
            
            PhotoRotateOptionView(
                title: "Right",
                iconName: "rotate.right",
                isSelected: false,
                action: onRotateRight
            )
            
            PhotoRotateOptionView(
                title: "Flip H",
                iconName: "arrow.left.and.right.righttriangle.left.righttriangle.right",
                isSelected: transform.isFlippedHorizontally,
                action: onFlipHorizontal
            )
            
            PhotoRotateOptionView(
                title: "Flip V",
                iconName: "arrow.up.and.down",
                isSelected: transform.isFlippedVertically,
                action: onFlipVertical
            )
            
        }
        
    }
    
}

// MARK: - Preview

private struct PhotoRotatePanelPreview: View {

    @State private var transform: PhotoTransform = .identity

    var body: some View {

        PhotoRotatePanelView(
            transform: transform,
            onRotateLeft: {
                transform.rotateCounterClockwise()
            },
            onRotateRight: {
                transform.rotateClockwise()
            },
            onStraightenChanged: { angle in
                // transform.setStraightenAngle(angle)
                transform.setDisplayStraightenAngle(angle)
            },
            onFlipHorizontal: {
                transform.toggleHorizontalFlip()
            },
            onFlipVertical: {
                transform.toggleVerticalFlip()
            },
            onResetStraighten: {
                transform.resetStraighten()
            },
            onResetAll: {
                transform.resetRotation()
                transform.resetStraighten()
                transform.resetFlip()
            }
        )
        .padding(AppSpacing.md)
        .frame(maxWidth: .infinity)
        .background(AppColors.background)
    }
}

#Preview {

    PhotoRotatePanelPreview()
        .preferredColorScheme(.dark)
}
