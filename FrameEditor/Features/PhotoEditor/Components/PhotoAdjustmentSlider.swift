//
//  PhotoAdjustmentSlider.swift
//  FrameEditor
//
//  Created by 이머영 on 12/10/26.
//

import Foundation
import SwiftUI

struct PhotoAdjustmentSlider: View {
    
    let type: PhotoAdjustmentType
    
    /// SwiftUI의 Slider는 값을 읽는 것뿐만 아니라 사용자 입력에 따라 값을 변경해야 한다
    /// 따라서 Binding<Float> 타입이 필요
    /// @Binding은 다른 곳에서 소유하고 있는 상태에 대한 읽기 및 쓰기 연결을 제공하는 Property Wrapper다
    /// PhotoAdjustment가 이미 편집 설정의 원본 데이터를 가지고 있기 때문에 @State로 관리하지 않는다
    @Binding var value: Float
    
    let onReset: () -> Void
    
    var body: some View {
        
        VStack(
            alignment: .leading,
            spacing: AppSpacing.xs
        ) {
            
            headerView
            
            sliderView
            
            rangeLabelView
            
        }
        
    }
    
}

// MARK: - Components

private extension PhotoAdjustmentSlider {
    
    var headerView: some View {
        
        HStack(spacing: AppSpacing.xs) {
            
            Text(type.title)
                .font(AppTypography.headline)
                .foregroundStyle(
                    AppColors.primaryText
                )
            
            Spacer()
            
            Text(formattedValue)
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.accent)
                .monospacedDigit()
            
            resetButton
            
        }
        
    }
    
    var sliderView: some View {
        
        Slider(
            value: $value,
            in: type.range,
            /// Slider의 값을 0.01 단위로 조절하도록 설정
            step: 0.01
        )
        .tint(AppColors.accent)
        .accessibilityLabel(type.title)
        .accessibilityValue(formattedValue)
        
    }
    
    var rangeLabelView: some View {
        
        HStack {
            
            Text(
                type.range.lowerBound,
                format: .number.precision(
                    .fractionLength(1)
                )
            )
            
            Spacer()
            
            Text(
                type.range.upperBound,
                format: .number.precision(
                    .fractionLength(1)
                )
            )
            
        }
        .font(AppTypography.small)
        .foregroundStyle(
            AppColors.secondaryText
        )
        /// 일반적으로 폰트에서는 숫자마다 글자 너비가 다를 수 있다
        /// monospacedDigit()을 적용하면 숫자 부분이 동일한 너비를 사용하도록 만들어 값이 변경될 때 발생하는 레이아웃
        ///     움직임을 줄일 수 있다
        .monospacedDigit()
        
    }
    
    var resetButton: some View {
        
        Button(action: onReset) {
            
            Image(
                systemName: "arrow.counterclockwise"
            )
            .font(
                .system(
                    size: 16,
                    weight: .medium
                )
            )
            .foregroundStyle(
                isModified
                    ? AppColors.secondaryText
                    : AppColors.secondaryText.opacity(0.4)
            )
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
            
        }
        .buttonStyle(.plain)
        .disabled(!isModified)
        .accessibilityLabel(
            "Reset \(type.title)"
        )
        
    }
    
}

// MARK: - Computed Properties

private extension PhotoAdjustmentSlider {
    
    var isModified: Bool {
        
        value != type.defaultValue
        
    }
    
    var formattedValue: String {
        
        if type == .brightness, value > 0 {
            
            return String(
                format: "+%.2f",
                value
            )
            
        }
        
        return String(
            format: "%.2f",
            value
        )
        
    }
    
}

// MARK: - Preview

#Preview {

    PhotoAdjustmentSlider(
        type: .brightness,
        value: .constant(0.3),
        onReset: {}
    )
    .padding(AppSpacing.md)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
