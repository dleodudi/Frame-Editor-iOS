//
//  HomeViewModel.swift
//  FrameEditor
//
//  Created by 이머영 on 12/5/26.
//

import Foundation
import Observation

@MainActor
/// UI에서 사용되는 상태를 관리하기 떄문에 MainActor로 격리한다
/// 이렇게 하면 프로젝트 목록 변경 등의 상태 접근을 MainActor에서 관리하도록 컴파일러의 검사를 받을 수 있다
@Observable
/// 기존 MVVM 방식에는 @Published를 사용했지만 iOS 17부터는 Observation Framework를 사용할 수 있다
/// Observation은 View가 읽은 프로퍼티에 대한 접근을 추적해 해당 프로퍼티가 변경됐을 때 관련 View가 갱신되도록 지원한다
///
/// 기존 방식                            |           Observation 방식
/// ObservableObject                      @Observable
/// @Published                                 일반 저장 프로퍼티
/// @StateObject                             @State
/// @ObservedObject                     일반 프로퍼티로 전달 가능
/// @EnvironmentObject                @Environment
/// $를 이용한 Binding                       필요시 @Bindable
final class HomeViewModel {
    
    /// 외부에서 프로젝트 목록을 읽을 수 있지만 직접 수정할 수는 없다
    /// 데이터를 변경하는 책임을 ViewModel에 두기 위한 캡슐화 방식이다
    private(set) var projects: [Project]
    
    init(projects: [Project] = []) {
        self.projects = projects
    }
    
    var recentProjects: [Project] {
        Array(
            projects
                .sorted {
                    $0.updatedAt > $1.updatedAt
                }
                .prefix(3)
        )
    }
    
    func deleteProject(id: UUID) {
        projects.removeAll() {
            $0.id == id
        }
    }
    
}
