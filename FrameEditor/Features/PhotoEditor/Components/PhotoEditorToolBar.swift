//
//  PhotoEditorToolBar.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct PhotoEditorToolBar: View {
    
    /// 단방향 데이터 흐름
    /// ToolBar에서는 @State 나 @Binding을 사용하지 않았다
    /// 선택 상태는 상위 PhotoEditorView에서 관리하고, ToolBar는 현재 선택 상태를 전달받아 화면에 표시하는 역할만 담당한다
    let selectedTool: PhotoEditorTool
    
    let onToolSelected: (PhotoEditorTool) -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            
            ForEach(PhotoEditorTool.allCases) { tool in
                
                toolButton(tool)
                
            }
            
        }
        .padding(.vertical, AppSpacing.xs)
    }
    
}

// MARK: - Components

private extension PhotoEditorToolBar {
    
    func toolButton(
        _ tool: PhotoEditorTool
    ) -> some View {
        
        let isSelected = selectedTool == tool
        
        return Button {
            onToolSelected(tool)
        } label: {
            VStack(spacing: AppSpacing.xs) {
                
                Image(systemName: tool.iconName)
                    .font(
                        .system(
                            size: 22,
                            weight: .medium
                        )
                    )
                
                Text(tool.title)
                    .font(AppTypography.caption)
                
                Circle()
                    .fill(
                        isSelected
                            ? AppColors.accent
                            : Color.clear
                    )
                    .frame(width: 4, height: 4)
                
            }
            .foregroundStyle(
                isSelected
                    ? AppColors.accent
                    : AppColors.secondaryText
            )
            .frame(maxWidth: .infinity)
            .frame(minHeight: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
        
    }
    
}

// MARK: - Preview

#Preview {
    
    PhotoEditorToolBar(
        selectedTool: .adjust,
        onToolSelected: { tool in
            print(tool.rawValue)
        }
    )
    .padding(AppSpacing.lg)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
    
}
