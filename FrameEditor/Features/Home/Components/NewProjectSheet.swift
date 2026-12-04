//
//  NewProjectSheet.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct NewProjectSheet: View {
    
    /// SwiftUI에서 현재 View가 속한 환경으로부터 DismissAction을 가져오는 코드
    /// 주의할 점은 dismiss가 선언된 View의 환경을 기준으로 동작한다는 점이다
    @Environment(\.dismiss)
    private var dismiss
    
    let onProjectSelected: (EditorType) -> Void
    
    var body: some View {
        ScrollView {
            VStack(
                alignment: .leading,
                spacing: AppSpacing.xl
            ) {
                
                headerView
                
//                projectTypesView
                
            }
            .padding(AppSpacing.lg)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
        }
        .scrollIndicators(.hidden)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background {
            AppColors.surface
                .ignoresSafeArea()
        }
    }
    
}

// MARK: - Components

private extension NewProjectSheet {
    
    var headerView: some View {
        VStack(
            alignment: .leading,
            spacing: AppSpacing.xs
        ) {
            HStack {
                
                Text("New Project")
                    .font(AppTypography.title)
                    .foregroundStyle(AppColors.primaryText)
                
                Spacer()
                
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(
                            .system(
                                size: 14,
                                weight: .semibold
                            )
                        )
                        .foregroundStyle(
                            AppColors.secondaryText
                        )
                        .frame(width: 44, height: 44)
                        .background(AppColors.card)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close")
            }
            
            Text("Choose a project type to get started.")
                .font(AppTypography.body)
                .foregroundStyle(AppColors.secondaryText)
        }
    }
    
    var projectTypesView: some View {
        VStack(spacing: AppSpacing.sm) {
            
            ProjectTypeRow(type: .photo) {
                onProjectSelected(.photo)
            }
            
            ProjectTypeRow(type: .video) {
                onProjectSelected(.video)
            }
            
        }
    }
    
}

// MARK: - Preview
#Preview {
    NewProjectSheet { type in
        print("New \(type.rawValue) project selected")
    }
    .preferredColorScheme(.dark)
}
