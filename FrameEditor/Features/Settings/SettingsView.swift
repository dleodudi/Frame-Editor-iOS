//
//  SettingsView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import SwiftUI

struct SettingsView: View {
    var body: some View {
        VStack(spacing: AppSpacing.md) {
            
            Image(systemName: "gearshape")
                .font(
                    .system(
                        size: 48,
                        weight: .light
                    )
                )
                .foregroundStyle(AppColors.accent)
            
            Text("Settings")
                .font(AppTypography.largeTitle)
                .foregroundStyle(AppColors.primaryText)
            
            Text("Coming Soon")
                .font(AppTypography.body)
                .foregroundStyle(AppColors.secondaryText)
            
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background {
            AppColors.background
                .ignoresSafeArea()
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .preferredColorScheme(.dark)
}
