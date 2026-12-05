//
//  AppRoute.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import Foundation

/// NavigationStack의 데이터 기반 화면 전환에서는 경로에 사용되는 데이터가 Hashable을 준수해야 한다.
/// Project가 이미 Hashable을 준수하고 있으므로 AppRoute도 컴파일러를 통해 자동으로 Hashable 구현을 제공받을 수 있다
/// 현재는 프로젝트 전체를 전달하지만, 추후 실제 저장소 구현 후 프로젝트 ID만 전달하고 최신 데이터를 조회하는 방식으로 개선 가능
enum AppRoute: Hashable {
    
    case photoEditor(project: Project?)
    
    case videoEditor(project: Project?)
    
    case projects
    
    case settings
    
}

// MARK: - Route Factory

extension AppRoute {
    
    static func editor(
        type: EditorType,
        project: Project? = nil
    ) -> AppRoute {
        
        switch type {
        case .photo:
            return .photoEditor(project: project)
        case .video:
            return .videoEditor(project: project)
        }
        
    }
    
    static func editor(
        project: Project
    ) -> AppRoute {
        
        editor(
            type: project.type,
            project: project
        )
        
    }
    
}
