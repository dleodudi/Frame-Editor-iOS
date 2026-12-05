//
//  PhotoHistoryControlsView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct PhotoHistoryControlsView: View {
    
    let canUndo: Bool
    
    let canRedo: Bool
    
    let canCompare: Bool
    
    let onUndo: () -> Void
    
    let onRedo: () -> Void
    
    let onCompare: () -> Void
    
    var body: some View {
        HStack(spacing: AppSpacing.xxl) {
            
            controlButton(
                icon: "arrow.uturn.backward",
                label: "Undo",
                isEnabled: canUndo,
                action: onUndo
            )
            
            controlButton(
                icon: "arrow.uturn.forward",
                label: "Redo",
                isEnabled: canRedo,
                action: onRedo
            )
            
            controlButton(
                icon: "rectangle.split.2x1",
                label: "Compare",
                isEnabled: canCompare,
                action: onCompare
            )
            
        }
        .frame(maxWidth: .infinity)
    }
    
}

// MARK: - Components

private extension PhotoHistoryControlsView {
    
    func controlButton(
        icon: String,
        label: String,
        isEnabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        
        Button(action: action) {
            Image(systemName: icon)
                .font(
                    .system(
                        size: 20,
                        weight: .medium
                    )
                )
                .foregroundStyle(
                    isEnabled
                        ? AppColors.primaryText
                        : AppColors.secondaryText.opacity(0.4)
                )
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityLabel(label)
    }
    
}

// MARK: - Preview

#Preview {
    VStack(spacing: AppSpacing.lg) {

        PhotoHistoryControlsView(
            canUndo: false,
            canRedo: false,
            canCompare: false,
            onUndo: {},
            onRedo: {},
            onCompare: {}
        )

        PhotoHistoryControlsView(
            canUndo: true,
            canRedo: false,
            canCompare: true,
            onUndo: {},
            onRedo: {},
            onCompare: {}
        )
    }
    .padding(AppSpacing.lg)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
