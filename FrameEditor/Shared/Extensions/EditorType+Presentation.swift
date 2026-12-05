//
//  EditorType+Presentation.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import Foundation

extension EditorType {
    
    var displayName: String {
        switch self {
        case .photo:
            return "Photo"
        case .video:
            return "Video"
        }
    }
    
    var editorTitle: String {
        "\(displayName) Editor"
    }
    
    var editorSubtitle: String {
        "Edit your \(rawValue)s"
    }
    
    var projectTitle: String {
        "\(displayName) Project"
    }
    
    var projectSubtitle: String {
        "Create a new \(rawValue) project"
    }
    
    var iconName: String {
        switch self {
        case .photo:
            return "photo"
        case .video:
            return "play.rectangle"
        }
    }
    
    var thumbnailIconName: String {
        switch self {
        case .photo:
            return "photo"
        case .video:
            return "film"
        }
    }
    
}
