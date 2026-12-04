//
//  Project.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import Foundation

/// 편집 중인 데이터와 기존 데이터를 분리하거나, 나중에 Undo / Redo를 구현할 떄도 값 타입의 특성이 유용하다
/// 다만 struct를 사용한다고 Undo / Redo가 자동으로 구현되는 것은 아니고, 별도의 편집 상태 및 이력 관리가 필요하다
///
/// UIImage를 저장하지 않는 이유는 사진 및 영상 편집 앱은 대용량 미디어를 다루기 떄문에 모델에 이미지 객체를 직접 보관하기 보다는
/// 파일 이름이나 식별자를 저장하고 필요할 때 불러오는 방식이 적절하다
struct Project: Identifiable, Codable, Hashable {
    
    /// 프로젝트 고유 식별자
    let id: UUID
    
    /// 프로젝트 이름
    var name: String
    
    /// 사진 또는 영상
    let type: EditorType
    
    /// 프로젝트 생성 날짜
    let createdAt: Date
    
    /// 마지막 수정 날짜
    var updatedAt: Date
    
    /// 영상 길이(초)
    var duration: TimeInterval?
    
    /// 썸네일 파일 이름
    var thumbnailFileName: String?
    
    init(
        id: UUID = UUID(),
        name: String,
        type: EditorType,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        duration: TimeInterval? = nil,
        thumbnailFileName: String? = nil
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.duration = duration
        self.thumbnailFileName = thumbnailFileName
    }
    
}
