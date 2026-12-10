//
//  PhotoAdjustmentPanelView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/10/26.
//

import Foundation
import SwiftUI

struct PhotoAdjustmentPanelView: View {
    
    // MARK: - Properties
    
    let adjustment: PhotoAdjustment
    
    let onValueChanged: (Float, PhotoAdjustmentType) -> Void
    
    let onReset: (PhotoAdjustmentType) -> Void
    
    let onResetAll: () -> Void
    
    // MARK: - UI State
    
    @State private var selectedType: PhotoAdjustmentType = .brightness
    
    // MARK: - Body
    
    var body: some View {
        
        VStack(spacing: AppSpacing.sm) {
            
            adjustmentSliderView
            
            adjustmentOptionsView
            
            resetAllButton
            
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

private extension PhotoAdjustmentPanelView {
    
    var adjustmentSliderView: some View {
        
        PhotoAdjustmentSlider(
            type: selectedType,
            value: adjustmentBinding(
                for: selectedType
            ),
            onReset: {
                
                onReset(selectedType)
                
            }
        )
        
    }
    
    var adjustmentOptionsView: some View {
        
        HStack(spacing: AppSpacing.xs) {
            
            ForEach(
                PhotoAdjustmentType.allCases
            ) { type in
                
                PhotoAdjustmentOptionView(
                    type: type,
                    isSelected: selectedType == type,
                    isModified: adjustment.value(for: type) != type.defaultValue,
                    action: {
                        
                        selectedType = type
                        
                    }
                )
                
            }
            
        }
        
    }
    
    var resetAllButton: some View {
        
        Button(action: onResetAll) {
            
            Text("Reset All")
                .font(AppTypography.caption)
                .foregroundStyle(
                    adjustment.isIdentity
                        ? AppColors.secondaryText.opacity(0.4)
                        : AppColors.accent
                )
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            
        }
        .buttonStyle(.plain)
        .disabled(adjustment.isIdentity)
        
    }
    
}

// MARK: - Binding

private extension PhotoAdjustmentPanelView {
    
    /// 가장 중요한 부분
    /// 일반적으로 SwiftUI에서 Binding을 생성할 때 @State로 생성하는데
    /// 현재는 PhotoAdjustmentView는 값을 직접 소유하지 않고 ViewModel에 있는 편집 설정을 전달받아 표시하고 있다
    /// 또한 ViewModel에서는 private(set)으로 접근을 제한했다
    /// 그래서 Custom Binding을 활용하는 것이다
    /// "사용자 입력이 ViewModel을 거쳐 모델에 반영되고, 변경된 모델이 다시 UI에 전달되는 구조다"
    /// 이 방식의 장점은 View에서 편집 설정을 직접 변경하지 않으면서도 Slider와 연결할 수 있다는 것이다
    /// ViewModel은 값 변경 전후에 유효성 검증, 렌더링 요청, Undo 기록 등 필요한 비즈니스 로직을 추가할 수 있다
    func adjustmentBinding(
        for type: PhotoAdjustmentType
    ) -> Binding<Float> {
        
        Binding(
            get: {
                
                adjustment.value(for: type)
                
            },
            set: { newValue in
                
                onValueChanged(newValue, type)
                
            }
        )
        
    }
    
}

// MARK: - Preview

private struct PhotoAdjustmentPanelPreview: View {

    @State private var adjustment:
        PhotoAdjustment = .identity

    var body: some View {

        PhotoAdjustmentPanelView(
            adjustment: adjustment,
            onValueChanged: { value, type in

                adjustment.setValue(
                    value,
                    for: type
                )
            },
            onReset: { type in

                adjustment.reset(type)
            },
            onResetAll: {

                adjustment.resetAll()
            }
        )
        .padding(AppSpacing.md)
        .background(AppColors.background)
    }
}

#Preview {

    PhotoAdjustmentPanelPreview()
        .preferredColorScheme(.dark)
}
