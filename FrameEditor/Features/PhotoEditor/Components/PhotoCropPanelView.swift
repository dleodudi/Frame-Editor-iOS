//
//  PhotoCropPanelView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/23/26.
//

import SwiftUI

/// 사진 Crop 편집을 위한 도구 패널
struct PhotoCropPanelView: View {
    
    // MARK: - Properties
    /// 외부에서 상태를 전달받고 사용자 입력은 Closure를 통해 전달하는 구조
    
    let selectedAspectRatio: PhotoCropAspectRatio
    
    let imageSize: CGSize
    
    let canReset: Bool
    
    let canApply: Bool
    
    var canSelectAspectRatio: Bool = true
    
    let onAspectRatioSelected: (PhotoCropAspectRatio) -> Void
    
    let onReset: () -> Void
    
    let onCancel: () -> Void
    
    let onApply: () -> Void
    
    // MARK: - Body
    
    var body: some View {
        
        VStack(
            alignment: .leading,
            spacing: AppSpacing.md
        ) {
            
            headerView
            
            aspectRatioSection
            
            actionButtonsView
            
        }
        .padding(AppSpacing.md)
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.lg
            )
        )
        
    }
}

// MARK: - Header

private extension PhotoCropPanelView {

    var headerView: some View {

        HStack {

            Text("Crop")
                .font(AppTypography.sectionTitle)
                .foregroundStyle(
                    AppColors.primaryText
                )

            Spacer()

            Button(action: onReset) {

                Text("Reset")
                    .font(AppTypography.caption)
                    .foregroundStyle(
                        canReset
                            ? AppColors.accent
                            : AppColors.secondaryText
                    )
                    .padding(
                        .vertical,
                        AppSpacing.xs
                    )
                    .padding(
                        .leading,
                        AppSpacing.xs
                    )
            }
            .buttonStyle(.plain)
            .disabled(!canReset)
            
        }
        
    }
    
}

// MARK: - Aspect Ratio Section

private extension PhotoCropPanelView {

    var aspectRatioSection: some View {

        VStack(
            alignment: .leading,
            spacing: AppSpacing.sm
        ) {

            Text("Aspect Ratio")
                .font(AppTypography.caption)
                .foregroundStyle(
                    AppColors.secondaryText
                )

            aspectRatioOptions
            
        }
        
    }
    
    var aspectRatioOptions: some View {

        /// ScrollViewReader를 사용하는 이유
        /// - Aspect Ratio 옵션은 총 9개이기 때문에 모든 옵션을 한 화면에 표시하기 어렵다
        /// - 단순한 가로 ScrollView만 사용해도 되지만, ScrollViewReader를 추가하면 선택된 옵션이 화면 밖에 있는 경우 자동으로 해당 위치까지 스크롤 할 수 있다
        /// - ex) crop 현집 화면에 다시 진입했을 때 9:16이 선택된 상태라면 해당 옵션이 보이는 위치로 이동할 수 있다
        /// - id(aspectRatio) 를 통해 각 옵션의 위치를 식별하고, proxy.scrollTo()를 통해 해당 위치로 이동하는 구조
        ScrollViewReader { proxy in

            ScrollView(
                .horizontal,
                showsIndicators: false
            ) {

                HStack(spacing: AppSpacing.xs) {

                    ForEach(PhotoCropAspectRatio.allCases) { aspectRatio in

                        PhotoCropOptionView(
                            aspectRatio: aspectRatio,
                            imageSize: imageSize,
                            isSelected:
                                selectedAspectRatio == aspectRatio,
                            action: {
                                onAspectRatioSelected(aspectRatio)
                            }
                        )
                        .disabled(!canSelectAspectRatio)
                        .opacity(
                            canSelectAspectRatio ? 1.0 : 0.45
                        )
                        .id(aspectRatio)
                        
                    }
                    
                }
                
            }
            .onAppear {

                proxy.scrollTo(
                    selectedAspectRatio,
                    anchor: .center
                )
                
            }
            .onChange(of: selectedAspectRatio) { _, newValue in

                withAnimation(.easeInOut(duration: 0.2)) {

                    proxy.scrollTo(
                        newValue,
                        anchor: .center
                    )
                    
                }
                
            }
            
        }
        
    }
    
}

// MARK: - Action Buttons

private extension PhotoCropPanelView {

    var actionButtonsView: some View {

        HStack(spacing: AppSpacing.sm) {

            cancelButton

            applyButton
            
        }
        
    }
    
    var cancelButton: some View {

        Button(action: onCancel) {

            Text("Cancel")
                .font(AppTypography.headline)
                .foregroundStyle(
                    AppColors.primaryText
                )
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(AppColors.card)
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: AppRadius.md
                    )
                )
                .overlay {

                    RoundedRectangle(
                        cornerRadius: AppRadius.md
                    )
                    .strokeBorder(
                        AppColors.divider,
                        lineWidth: 1
                    )
                }
            
        }
        .buttonStyle(.plain)
        
    }
    
    var applyButton: some View {

        Button(action: onApply) {

            Text("Apply")
                .font(AppTypography.headline)
                .foregroundStyle(
                    canApply
                        ? AppColors.background
                        : AppColors.secondaryText
                )
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(

                    canApply
                        ? AppColors.accent
                        : AppColors.card
                )
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: AppRadius.md
                    )
                )
            
        }
        .buttonStyle(.plain)
        .disabled(!canApply)
        
    }
    
}

// MARK: - Preview

private struct PhotoCropPanelPreview: View {

    @State private var selectedAspectRatio:
        PhotoCropAspectRatio = .free

    @State private var appliedAspectRatio:
        PhotoCropAspectRatio = .free

    @State private var lastAction: String = "-"

    private let imageSize = CGSize(
        width: 400,
        height: 300
    )

    var body: some View {

        VStack(spacing: AppSpacing.lg) {

            PhotoCropPanelView(
                selectedAspectRatio: selectedAspectRatio,
                imageSize: imageSize,
                canReset: selectedAspectRatio != .free,
                canApply:
                    selectedAspectRatio != appliedAspectRatio,
                onAspectRatioSelected: { aspectRatio in

                    selectedAspectRatio = aspectRatio

                    lastAction =
                        "Selected \(aspectRatio.title)"
                },
                onReset: {

                    selectedAspectRatio = .free

                    lastAction = "Reset"
                },
                onCancel: {

                    selectedAspectRatio = appliedAspectRatio

                    lastAction = "Cancel"
                },
                onApply: {

                    appliedAspectRatio = selectedAspectRatio

                    lastAction = "Apply"
                }
            )

            statusView
            
        }
        .padding(AppSpacing.md)
        .frame(maxWidth: .infinity)
        .background(AppColors.background)
        
    }
    
}

private extension PhotoCropPanelPreview {

    var statusView: some View {

        VStack(
            alignment: .leading,
            spacing: AppSpacing.sm
        ) {

            statusRow(
                title: "Selected Ratio",
                value: selectedAspectRatio.title
            )

            statusRow(
                title: "Applied Ratio",
                value: appliedAspectRatio.title
            )

            statusRow(
                title: "Last Action",
                value: lastAction
            )
            
        }
        .padding(AppSpacing.md)
        .background(AppColors.surface)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.md
            )
        )
        
    }

    func statusRow(
        title: String,
        value: String
    ) -> some View {

        HStack {

            Text(title)
                .font(AppTypography.caption)
                .foregroundStyle(
                    AppColors.secondaryText
                )

            Spacer()

            Text(value)
                .font(AppTypography.headline)
                .foregroundStyle(
                    AppColors.primaryText
                )
            
        }
        
    }
    
}

#Preview("Interactive Crop Panel") {

    PhotoCropPanelPreview()
        .preferredColorScheme(.dark)
    
}
