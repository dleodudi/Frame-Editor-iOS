//
//  PhotoEditorViewModel.swift
//  FrameEditor
//
//  Created by 이머영 on 12/6/26.
//

import SwiftUI
import Foundation
import Observation
import PhotosUI
import UIKit

@MainActor
@Observable
final class PhotoEditorViewModel {
    
    // MARK: - Editor State
    
    private(set) var selectedTool: PhotoEditorTool = .adjust
    
    /// 원본을 보존하지 않으면 이전 상태로 돌아가거나 편집 설정을 정확하게 재조정하기 어렵다
    /// 비파괴 편집 : 원본 이미지를 유지하고 편집 설정을 별도로 관리하는 방식
    private(set) var originalImage: UIImage?
    
    private(set) var editedImage: UIImage?
    
    private(set) var adjustment: PhotoAdjustment = .identity
    
    // MARK: - Loading State
    
    /// 앞으로 UI에서 사용할 이미지 로딩 상태를 미리 정의
    /// 이미지 로딩에 실패하더라도 기존에 불러온 이미지는 유지하도록 구현
    /// 사용자가 새로운 사진을 선택했는데 로딩이 실패했다는 이유로 기존 편집 이미지까지 사라지는 것을 방지하기 위함
    private(set) var isLoading = false
    
    private(set) var errorMessage: String?
    
    /// 비동기 작업을 관리하기 위한 내부 프로퍼티
    /// UI가 이 값의 변경을 관찰할 필요는 없다
    /// 그래서 @ObservationIgnored를 적용해 Observation의 추적 대상에서 제외
    /// 이러한 비동기 경쟁 상태는 이미지 편집뿐 아니라 검색, API 통신, 이미지 다운로드 등에서도 발생할 수 있다
    @ObservationIgnored
    private var activeLoadID: UUID?
    
    private let imageLoader: any PhotoImageLoading
    
    // 렌더링 요청 처리 상태
    private(set) var isRendering = false
    
    // 렌더링 오류 메시지
    private(set) var renderingErrorMessage: String?
    
    // 현재 렌더링 Task 관리
    @ObservationIgnored
    private var renderingTask: Task<Void, Never>?
    
    // 최신 요청 식별
    @ObservationIgnored
    private var activeRenderID: UUID?
    
    // 이미지 편집 엔진
    private let editingEngine: any PhotoEditing
    
    // 렌더링 대기 시간
    private let renderingDebounce: Duration
    
//    init(
//        imageLoader: any PhotoImageLoading = PhotoImageLoader()
//    ) {
//        self.imageLoader = imageLoader
//    }
    
    init(
        imageLoader: (any PhotoImageLoading)? = nil,
        editingEngine: (any PhotoEditing)? = nil,
        renderingDebounce: Duration = .milliseconds(80)
    ) {
        self.imageLoader = imageLoader ?? PhotoImageLoader()
        self.editingEngine = editingEngine ?? PhotoEditingEngine()
        self.renderingDebounce = renderingDebounce
    }
    
    // MARK: - Computed Properties
    
    var hasImage: Bool {
        originalImage != nil
    }
    
    /// View에서는 원본인지 편집 결과인지 판단할 필요없이 다음 프로퍼티 사용
    var displayImage: UIImage? {
        editedImage ?? originalImage
    }
    
    var canExport: Bool {
        displayImage != nil
        && !isLoading
        && !isRendering
        && renderingErrorMessage == nil
        && (
            adjustment.isIdentity
            || editedImage != nil
        )
    }
    
    /// Reset 버튼 활성화 여부 등을 결정할 떄 사용 가능
    var hasAdjustments: Bool {
        
        !adjustment.isIdentity
        
    }
    
    // MARK: - Editor Actions
    
    func selectTool(_ tool: PhotoEditorTool) {
        selectedTool = tool
    }
    
    // MARK: - Adjustment Actions
    
    func updateAdjustment(
        _ value: Float,
        for type: PhotoAdjustmentType
    ) {
        
        guard hasImage, !isLoading else {
            return
        }
        
        let previousAdjustment = adjustment
        
        adjustment.setValue(
            value,
            for: type
        )
        
        /// 변경 전과 변경 후의 PhotoAdjustment를 비교하고 있다
        /// 실제 설정값이 변경되지 않았다면 새로운 렌더링을 요청하지 않는다
        /// ex) Clamping으로 인해 이미 최대값인 상태에서 더 큰 값이 전달되더라도 렌더링을 다시 실행할 필요가 없다
        guard previousAdjustment != adjustment else {
            
            return
        }
        
        requestRendering()
        
    }
    
    func resetAdjustment(_ type: PhotoAdjustmentType) {
        
        updateAdjustment(
            type.defaultValue,
            for: type
        )
        
    }
    
    func resetAllAdjustments() {
        
        guard hasImage, !isLoading else {
            return
        }
        
        adjustment = .identity
        
        requestRendering()
        
    }
    
    // MARK: - Photo Loading
    
    func loadPhoto(
        from source: any PhotoImageSource
    ) async {
        
        guard !Task.isCancelled else {
            return
        }
        
        cancelRendering()
        
        renderingErrorMessage = nil
        
        let loadID = UUID()
        
        activeLoadID = loadID
        
        isLoading = true
        
        errorMessage = nil
        
        /// 함수가 정상적으로 종료되거나 중간에 return을 하더라도 등록된 defer 블록이 실행된다
        /// 따라서 리소스 정리나 로딩 상태 초기화에 자주 사용
        defer {
            if activeLoadID == loadID {
                isLoading = false
                activeLoadID = nil
                
                /// 이 코드는 새로운 사진을 불러오는데 실패했을 때 기존 사진의 편집 설정을 다시 렌더링하기 위한 코드다
                /// 사진 교체를 시작할 때 이전 렌더링 Task를 취소했기 때문에 기존 설정값과 표시 중인 이미지가 일치하지 않을 가능성이 있다
                /// 기존 사진을 성공적으로 교체하기 전까지는 사용자의 편집 내용을 보존하는 것이 중요하다
                if !Task.isCancelled,
                   errorMessage != nil,
                   hasImage,
                   !adjustment.isIdentity {
                    
                    requestRendering()
                }
            }
        }
        
        do {
            
            let image = try await imageLoader.loadImage(
                from: source
            )
            
            try Task.checkCancellation()
            
            guard activeLoadID == loadID else {
                return
            }
            
            /// 새 사진을 불러왔을 때, 현재 편집 결과가 없으면 원본 이미지가 표시 대상이 되는 구조
            /// 불필요하게 별도의 비트맵 복사본을 생성하지 않는다
            originalImage = image
            
            editedImage = nil
            
            adjustment = .identity
            
        } catch is CancellationError {
            
        } catch {
            
            guard !Task.isCancelled,
                  activeLoadID == loadID else {
                return
            }
            
            errorMessage = error.localizedDescription
            
            #if DEBUG
            print(
                "Photo loading failed:",
                error.localizedDescription
            )
            #endif
            
        }
        
    }
    
    // MARK: - Error Handling
    
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Image Rendering
    
    private func requestRendering() {
        
        // 1. 기존 렌더링 작업 취소
        
        cancelRendering()
        
        renderingErrorMessage = nil
        
        // 2. 렌더링 가능 여부 확인
        
        guard let originalImage,
              !isLoading else {
            
            return
        }
        
        // 3. Identity 최적화
        /// 모든 편집 설정이 기본값이라면 굳이 Core Image 엔진을 호출할 필요가 없다
        /// 기존 displayImage의 구현 덕분에 editedImage를 nil로 변경하는 것만으로 원본 이미지가 표시된다
        guard !adjustment.isIdentity else {
            
            editedImage = nil
            
            return
        }
        
        // 4. 현재 요청 데이터 저장
        /// 현재 렌더링 요청에서 사용할 데이터를 미리 저장하는 부분이다
        /// PhotoAdjustment는 Struct로 구현했기 때문에 Value Type이다
        /// 이후 사용자가 Slider를 움직여 ViewModel의 adjsutment를 변경하더라도 기존 Task가 가지고 잇는 currentAdjustment는 변경되지 않는다
        /// 각 요청이 자신에게 해당하는 편집 설정값을 독립적으로 유지하게 하는 것이다
        let renderID = UUID()
        
        let currentAdjustment = adjustment
        
        let engine = editingEngine
        
        let debounce = renderingDebounce
        
        activeRenderID = renderID
        
        isRendering = true
        
        // 5. 비동기 렌더링 작업 생성
        /// PhotoEditorViewModeldms @MainActor로 선언되어 있다
        /// 이 메서드는 생성한 Task는 해당 Actor Isolation을 상속받아 실행된다
        /// 하지만 다음 코드에서는 별도의 PhotoEditingEngine Actor로 실행 영역이 전환된다
        /// 따라서 별도의 DispatchQueue.main.async 가 없어도 ViewModel의 상태 변경은 이미 MainActor에서 이루어진다
        /// 또한 Task.detached 를 사용할 필요도 없다. 이미지 처리 영역을 이미 별도의 Actor로 분리해 두었기 때문이다
        
        /// ViewModel은 renderingTask를 보관하고 있다
        /// Task가 ViewModel을 강하게 참조하면 작업이 완료될 때까지 ViewModel의 생명주기가 불필요하게 연잘될 수 있다
        /// 현재 코드에서는 렌더링을 기다리는 동안 ViewModel을 강하게 보관하지 않고, 결과를 반영하는 시점에만 다음과 같이 접근한다
        /// weak self 자체가 Task를 취소해 주는 것은 아니므로 화면 종료 시 작업을 명시적으로 취소하는 코드도 추가할 수 있다
        renderingTask = Task { [weak self] in
            
            /// 이전 Task가 늦게 종료되더라도 현재 실행 중인 새로운 Task의 상태를 변경하면 안된다
            /// ex) Task B가 실행 중인데 취소 Task A의 defer에서 isRendering = false를 실행하면 실제 상태와 UI 상태가 달라진다
            /// 따라서 결과를 반영할 때뿐만 아니라 상태를 정리할 때도 최신 요청 ID를 확인하는 것이다
            defer {
                
                if let self,
                   self.activeRenderID == renderID {
                    
                    self.isRendering = false
                    
                    self.activeRenderID = nil
                    
                    self.renderingTask = nil
                    
                }
                
            }
            
            do {
                
                // 6. Debounce
                
                try await Task.sleep(
                    for: debounce
                )
                
                try Task.checkCancellation()
                
                // 7. 원본 이미지 렌더링
                
                let result = try await engine.render(
                    image: originalImage,
                    adjustment: currentAdjustment
                )
                
                try Task.checkCancellation()
                
                // 8. 최신 요청 검증
                
                guard let self,
                      self.activeRenderID == renderID else {
                    
                    return
                }
                
                // 9. 편집 결과 확인
                
                self.editedImage = result
                
            } catch is CancellationError {
                
                // 정상적인 작업 취소
                
            } catch {
                
                guard !Task.isCancelled,
                      let self,
                      self.activeRenderID == renderID else {
                    
                    return
                }
                
                self.renderingErrorMessage = error.localizedDescription
                
                #if DEBUG
                print(
                    "Photo rendering failed:",
                    error.localizedDescription
                )
                #endif
                
            }
            
        }
        
    }
    
    func cancelRendering() {
        
        /// 이전 작업이 유효하지 않다는 것을 표시
        activeRenderID = nil
        
        /// 강제 종료가 아닌 협력적 취소(Cooperative Cancellation)이기 때문에 취소 요청 이후에도 작업이 잠시 실행될 수 있다
        /// UUID를 무효화하면 그런 작업의 결과도 안전하게 무시할 수 있다
        renderingTask?.cancel()
        
        renderingTask = nil
        
        isRendering = false
        
    }
    
    func retryRendering() {
        
        requestRendering()
        
    }
    
    func clearRenderingError() {
        
        renderingErrorMessage = nil
        
    }
    
    func waitForRendering() async {
        
        await renderingTask?.value
        
    }
    
}
