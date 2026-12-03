//
//  FrameEditorApp.swift
//  FrameEditor
//
//  Created by 이머영 on 12/4/26.
//

import SwiftUI

@main
struct FrameEditorApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                /// 시스템 설정과 관계없이 다크모드로 표시
                .preferredColorScheme(.dark)
        }
    }
}
