//
//  EditorSelectionView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct EditorSelectionView: View {
    
    /// 어떤 편집 유형이 선택됐는지 부모 View에 알려줘야 하기 때문에 EditorType을 매개변수로 받는 Closure를 사용한다.
    let onEditorSelected: (EditorType) -> Void
    
    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            
            EditorCardView(type: .photo) {
                onEditorSelected(.photo)
            }
            
            EditorCardView(type: .video) {
                onEditorSelected(.video)
            }
            
        }
    }
    
}

// MARK: - Preview

#Preview {
    EditorSelectionView { type in
        print("\(type.rawValue) selected")
    }
    .padding(AppSpacing.lg)
    .background(AppColors.background)
    .preferredColorScheme(.dark)
}
