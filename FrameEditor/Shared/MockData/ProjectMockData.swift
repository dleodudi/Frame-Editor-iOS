//
//  ProjectMockData.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import Foundation

enum ProjectMockData {
    
    static let projects: [Project] = [
        Project(
            name: "Summer Trip",
            type: .video,
            /// 24 * 60 * 60 = 86400 은 하루를 초 단위로 표현한 값이다
            createdAt: .now.addingTimeInterval(-86400 * 3),
            updatedAt: .now,
            duration: 42
        ),
        
        Project(
            name: "City Moments",
            type: .photo,
            createdAt: .now.addingTimeInterval(-86400 * 2),
            updatedAt: .now.addingTimeInterval(-86400)
        ),
        
        Project(
            name: "Town Moments",
            type: .photo,
            createdAt: .now.addingTimeInterval(-86400 * 2),
            updatedAt: .now.addingTimeInterval(-86400)
        ),
        
        Project(
            name: "Weekend Vlog",
            type: .video,
            createdAt: .now.addingTimeInterval(-86400 * 5),
            updatedAt: .now.addingTimeInterval(-86400 * 3),
            duration: 84
        ),
        
        Project(
            name: "Daily Vlog",
            type: .video,
            createdAt: .now.addingTimeInterval(-86400 * 5),
            updatedAt: .now.addingTimeInterval(-86400 * 3),
            duration: 84
        )
    ]
    
}
