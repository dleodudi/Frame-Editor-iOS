//
//  HomeHeaderView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/4/26.
//

import SwiftUI

struct HomeHeaderView: View {
    
    /// 클로저를 이용한 책임 분리
    let onSettingsTapped: () -> Void
    
    var body: some View {
        HStack(alignment: .center){
            
            VStack(
                alignment: .leading,
                spacing: AppSpacing.xxs
            ) {
                Text("Frame Editor")
                    .font(AppTypography.largeTitle)
                    .foregroundStyle(AppColors.primaryText)
                
                Text("Every frame, your way.")
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.secondaryText)
            }
            
            Spacer()
            
            Button(action: onSettingsTapped) {
                Image(systemName: "gearshape")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 44, height: 44)
                    .background(AppColors.surface)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            /// 이미지만 존재하는 버튼에 의미를 부여하는 코드
            /// VoiceOver를 사용하는 사용자도 해당 버튼이 설정 버튼이라는 것을 알 수 있음
            /// 이미지나 아이콘으로만 구성된 버튼에는 접근성도 함께 고려해야 함
            .accessibilityLabel("Settings")
        }
    }
    
}

// MARK: - Preview

#Preview {
    HomeHeaderView(onSettingsTapped: {})
        .padding(AppSpacing.lg)
        .background(AppColors.background)
        .preferredColorScheme(.dark)
}
