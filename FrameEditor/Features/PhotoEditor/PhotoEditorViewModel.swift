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
    
    //    private(set) var adjustment: PhotoAdjustment = .identity
    private(set) var editState: PhotoEditState = .identity
    
    /// 마지막으로 렌더링 성공한 상태 저장
    private(set) var lastRenderedState: PhotoEditState?
    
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
    
    /// 캐싱 구조 설계
    /// 캐싱은 이미 계산한 결과를 저장해 두었다가 동일한 결과가 필요할 때 재사용하는 기술
    /// 필터 탭 진입 시 생성 후에 캐싱 이용
    private(set) var filterThumbnails: [PhotoFilter: UIImage] = [:]
    
    private(set) var isGeneratingThumbnails = false
    
    private(set) var thumbnailErrorMessage: String?
    
    // 현재 로딩에 성공한 원본 사진을 식별하기 위한 값
    private(set) var photoID: UUID?
    
    @ObservationIgnored
    private var thumbnailTask: Task<Void, Never>?
    
    // 각각의 썸네일 생성 요청을 식별하는 값
    @ObservationIgnored
    private var activeThumbnailID: UUID?
    
    private let thumbnailEngine: any PhotoThumbnailGenerating
    
    private let thumbnailMaxPixelSize = 256
    
    @ObservationIgnored
    private var isEditorActive = true
    
    private(set) var cropSession: PhotoCropSession?
    
    /// Crop을 제외한 편집 결과 이미지
    private(set) var uncroppedPreviewImage: UIImage?
    
    /// Crop Preview 렌더링 진행 여부
    private(set) var isPreparingCropPreview = false
    
    /// Crop Preview 렌더링 오류
    private(set) var cropPreviewErrorMessage: String?
    
    /// 마지막으로 생성한 Crop Preview의 편집 상태
    private(set) var lastCropPreviewState: PhotoEditState?
    
    /// Crop Preview 렌더링 작업
    @ObservationIgnored
    private var cropPreviewTask: Task<Void, Never>?
    
    /// 최신 Crop Preview 요청 식별자
    @ObservationIgnored
    private var activeCropPreviewID: UUID?
    
    /// Crop 편집 진입 이전에 선택되어 있던 Tool
    @ObservationIgnored
    private var previousToolBeforeCrop: PhotoEditorTool?
    
    init(
        imageLoader: (any PhotoImageLoading)? = nil,
        editingEngine: (any PhotoEditing)? = nil,
        renderingDebounce: Duration = .milliseconds(80),
        thumbnailEngine: (any PhotoThumbnailGenerating)? = nil
    ) {
        self.imageLoader = imageLoader ?? PhotoImageLoader()
        self.editingEngine = editingEngine ?? PhotoEditingEngine()
        self.renderingDebounce = renderingDebounce
        self.thumbnailEngine = thumbnailEngine ?? PhotoThumbnailEngine()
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
        
        hasImage
        && !isLoading
        && !isRendering
        && renderingErrorMessage == nil
        && isPreviewUpToDate
        
    }
    
    /// adjustment를 완전히 제거하면 기존 UI 코드까지 수정해야 한다
    /// 하지만 computed Property로 유지하면 내부 상태 관리 구조가 변경되더라도 기존 View에서는 동일한 방식으로 접근할 수 있다
    /// 이렇게 하면 데이터는 한 곳에서 관리하면 서 기존 인터페이스를 유지할 수 있다
    var adjustment: PhotoAdjustment {
        editState.adjustment
    }
    
    var selectedFilter: PhotoFilter {
        editState.filter
    }
    
    var transform: PhotoTransform {
        editState.transform
    }
    
    var rotation: PhotoRotation {
        transform.rotation
    }
    
    var straightenAngle: Double {
        transform.straightenAngle
    }
    
    var isFlippedHorizontally: Bool {
        transform.isFlippedHorizontally
    }
    
    var isFlippedVertically: Bool {
        transform.isFlippedVertically
    }
    
    var hasRotationEdits: Bool {
        transform.hasRotation || transform.hasFlip
    }
    
    /// Reset 버튼 활성화 여부 등을 결정할 떄 사용 가능
    var hasAdjustments: Bool {
        //        !adjustment.isIdentity
        !editState.adjustment.isIdentity
        
    }
    
    var hasFilter: Bool {
        !editState.filter.isIdentity
    }
    
    var hasEdits: Bool {
        !editState.isIdentity
    }
    
    var isPreviewUpToDate: Bool {
        
        guard hasImage else {
            
            return false
        }
        
        if editState.isIdentity {
            
            return editedImage == nil
        }
        
        return editedImage != nil && lastRenderedState == editState
        
    }
    
    var currentRenderingTask: Task<Void, Never>? {
        
        renderingTask
        
    }
    
    var currentThumbnailTask: Task<Void, Never>? {
        
        thumbnailTask
        
    }
    
    var hasCompleteThumbnailCache: Bool {
        
        PhotoFilter.allCases.allSatisfy { filter in
            
            filterThumbnails[filter] != nil
        }
        
    }
    
    /// 현재 Crop 편집 중인지 확인한다.
    var isCropping: Bool {
        cropSession != nil
    }
    
    /// 현재 편집 중인 Crop 영역
    var draftCropRect: PhotoCropRect {
        cropSession?.draftCropRect ?? editState.transform.cropRect
    }
    
    /// 현재 선택한 Crop 비율
    var selectedCropAspectRatio: PhotoCropAspectRatio {
        cropSession?.selectedAspectRatio ?? .free
    }
    
    /// Crop 영역을 초기화할 수 있는지 확인한다.
    var canResetCrop: Bool {
        canInteractWithCrop && (cropSession?.canReset ?? false)
    }
    
    /// 현재 Crop 편집을 적용할 수 있는지 확인한다.
    var canApplyCrop: Bool {
        canInteractWithCrop
        && (cropSession?.canApply ?? false)
    }
    
    /// Crop만 제외한 이미지 편집 상태
    private var uncroppedEditState: PhotoEditState {
        
        var state = editState
        
        state.setCropRect(.identity)
        
        return state
        
    }
    
    /// Crop Preview가 현재 편집 상태와 일치하는지 확인한다
    var isCropPreviewUpToDate: Bool {
        
        guard isCropping,
              uncroppedPreviewImage != nil
                else {
            return false
        }
        
        return lastCropPreviewState == uncroppedEditState
        
    }
    
    /// Crop 비율 계산에 사용할 이미지 크기
    var cropPreviewImageSize: CGSize? {
        
        guard isCropPreviewUpToDate else {
            return nil
        }
        
        return uncroppedPreviewImage?.size
        
    }
    
    /// 테스트용 Task 접근 프로퍼티
    var currentCropPreviewTask: Task<Void, Never>? {
        cropPreviewTask
    }
    
    /// Crop 영역을 조작할 수 있는 상태인지 확인한다
    var canInteractWithCrop: Bool {
        
        isCropping
        && isCropPreviewUpToDate
        && !isPreparingCropPreview
        && !isLoading
        && cropPreviewErrorMessage == nil
        
    }
    
    // MARK: - Editor Actions
    
    func selectTool(_ tool: PhotoEditorTool) {
        
        /// 1. 사진 로딩 중에는 Tool 변경 제한
        guard !isLoading else {
            return
        }
        
        /// 2. Crop 편집 중에는 다른 Tool로 전환하지 않는다
        guard !isCropping else {
            return
        }
        
        /// 3. Crop Tool 선택
        if tool == .crop {
            
            beginCropEditing()
            
            return
            
        }
        
        /// 4. 일반 편집 Tool 선택
        selectedTool = tool
        
        /// 5. Filter Thumbnail 준비
        if tool == .filters {
            
            prepareFilterThumbnails()
            
        }
    }
    
    // MARK: - Adjustment Actions
    
    func updateAdjustment(
        _ value: Float,
        for type: PhotoAdjustmentType
    ) {
        
        guard hasImage, !isLoading, !isCropping else {
            return
        }
        
        let previousState = editState
        
        editState.updateAdjustment(
            value,
            for: type
        )
        
        /// 변경 전과 변경 후의 PhotoAdjustment를 비교하고 있다
        /// 실제 설정값이 변경되지 않았다면 새로운 렌더링을 요청하지 않는다
        /// ex) Clamping으로 인해 이미 최대값인 상태에서 더 큰 값이 전달되더라도 렌더링을 다시 실행할 필요가 없다
        guard previousState != editState else {
            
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
        
        guard hasImage, !isLoading, !isCropping else {
            return
        }
        
        let previousState = editState
        
        /// editState = .identity 로 하면 사용자가 선택한 필터까지 초기화 되기 떄문에 변경
        editState.resetAllAdjustments()
        
        guard previousState != editState else {
            
            return
        }
        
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
        
        /// 새로운 사진 불러오는 동안 기존 사진 썸네일 작업 취소
        /// 기존 캐시 삭제하지 않는것이 중요
        /// 사진 교체 실패했을 경우 기존 캐시 사용해야 하기 때문
        cancelThumbnailGeneration()
        
        cancelCropPreviewPreparation()
        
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
                
                /*
                /// 이 코드는 새로운 사진을 불러오는데 실패했을 때 기존 사진의 편집 설정을 다시 렌더링하기 위한 코드다
                /// 사진 교체를 시작할 때 이전 렌더링 Task를 취소했기 때문에 기존 설정값과 표시 중인 이미지가 일치하지 않을 가능성이 있다
                /// 기존 사진을 성공적으로 교체하기 전까지는 사용자의 편집 내용을 보존하는 것이 중요하다
                if !Task.isCancelled,
                   errorMessage != nil,
                   hasImage,
                   !isPreviewUpToDate {
                    
                    requestRendering()
                }
                
                /// 썸네일 생성 복구 로직 추가
                /// 사진을 교체할 때 현재 선택된 도구가 Filters라면 새로운 사진의 썸네일을 자동으로 생성한다
                /// 사진 교체에 실패한 경우에는 기존 캐시가 남아 있으므로 재사용하고, 기존 썸네일이 준비되지 않았다면 다시 생성한다
                if !Task.isCancelled,
                   selectedTool == .filters {
                    
                    prepareFilterThumbnails()
                    
                }*/
                
                /// 공통 복구 메서드를 만들었으므로 교체
                resumePendingWork()
                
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
            
            /// 새로운 사진이 성공적으로 교체됐을 때 캐시 초기화
            invalidateThumbnailCache()
            
            /// 이전 사진의 Crop 편집 상태 제거
            cropSession = nil
            
            invalidateCropPreview()
            
            previousToolBeforeCrop = nil
            
            if selectedTool == .crop {
                selectedTool = .adjust
            }
            
            photoID = UUID()
            
            /// 새 사진을 불러왔을 때, 현재 편집 결과가 없으면 원본 이미지가 표시 대상이 되는 구조
            /// 불필요하게 별도의 비트맵 복사본을 생성하지 않는다
            originalImage = image
            
            editedImage = nil
            
//            adjustment = .identity
            editState = .identity
            
            lastRenderedState = .identity
            
            #if DEBUG
            
            print("Original image updated")
            
            #endif
            
        } catch is CancellationError {
            
            #if DEBUG
            
            print("Photo loading cancelled")
            
            #endif
            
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
        
        guard let originalImage, isEditorActive, !isLoading else {
            
            return
        }
        
        // 3. Identity 최적화
        /// 모든 편집 설정이 기본값이라면 굳이 Core Image 엔진을 호출할 필요가 없다
        /// 기존 displayImage의 구현 덕분에 editedImage를 nil로 변경하는 것만으로 원본 이미지가 표시된다
//        guard !adjustment.isIdentity else {
//            
//            editedImage = nil
//            
//            return
//        }
        // MARK: - Identity Optimization
        
        guard !editState.isIdentity else {
            
            editedImage = nil
            
            lastRenderedState = .identity
            
            return
            
        }
        
        // MARK: - Rendering Snapshot
        
        // 4. 현재 요청 데이터 저장
        /// 현재 렌더링 요청에서 사용할 데이터를 미리 저장하는 부분이다
        /// PhotoAdjustment는 Struct로 구현했기 때문에 Value Type이다
        /// 이후 사용자가 Slider를 움직여 ViewModel의 adjsutment를 변경하더라도 기존 Task가 가지고 잇는 currentAdjustment는 변경되지 않는다
        /// 각 요청이 자신에게 해당하는 편집 설정값을 독립적으로 유지하게 하는 것이다
        let renderID = UUID()
        
//        let currentAdjustment = adjustment
        /// [Snapshot이 중요한 이유]
        /// 사용자가 필터를 빠르게 변경한다고 가정하면
        /// 각 Task는 생성될 때의 편집 상태를 독립적으로 가지고 있다
        /// PhotoEditState는 Struct 이기 때문에 이후 editState가 변경되더라도 이미 캡처한 currentState는 변경되지 않는다
        /// 이를 통히 비동기 작업 도중 편집 설정이 변경되어 발생하는 논리적인 상태 불일치를 방지할 수 있다
        let currentState = editState
        
        let engine = editingEngine
        
        let debounce = renderingDebounce
        
        activeRenderID = renderID
        
        isRendering = true
        
        // MARK: - Rendering Task
        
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
                    state: currentState
                )
                
                try Task.checkCancellation()
                
                // 8. 최신 요청 검증
                /// let self: ViewModel이 존재하는지 확인
                /// activeRenderId == renderID: 최신 렌더링 요청인지 확인
                /// editState == currentState: 현재 편집 상태와 요청 상태가 일치하는지 확인
                guard let self,
                      self.activeRenderID == renderID,
                      self.editState == currentState else {
                    
                    return
                }
                
                // 9. 편집 결과 확인
                /// 반드시 렌더링이 성공하고 검증까지 통과한 이후에 갱신해야 한다
                /// 렌더링 요청 시점에 lastREnderedState를 갱신하면 실제 이미지가 생성되지 않았는데도 최신 상태로 판단할 수 있기 떄문이다
                self.editedImage = result
                
                self.lastRenderedState = currentState
                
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
    
    // MARK: - Filter

    func selectFilter(
        _ filter: PhotoFilter
    ) {
        
        /// 사진이 없는 상태나 사진을 로딩하는 중에 필터를 적용하지 못하도록 방지
        guard hasImage, !isLoading, !isCropping else {
            
            return
        }
        
        /// 이미 선택된 필터를 다시 선택했을 때 불필요한 렌더링을 방지
        guard editState.filter != filter else {
            
            return
        }
        
        /// 편집 상태를 변경하고 렌더링을 요청
        /// 여기서 !isRendering을 guard 조건에 추가하지 않은 것도 의도적인 설계다
        /// 렌더링 중에도 사용자가 다른 필터를 선택할 수 있어야 하기 떄문이다. 기존 작업은 취소하고 새로운 편집 상태로 렌더링하면 된다
        editState.selectFilter(filter)
        
        requestRendering()
        
    }
    
    func resetFilter() {
        
        selectFilter(.original)
        
    }
    
    func resetAllEdits() {
        
        guard hasImage, !isLoading, !isCropping else {
            
            return
        }
        
        guard !editState.isIdentity else {
            
            return
        }
        
        editState.resetAll()
        
        requestRendering()
        
    }
    
    // MARK: - Filter Thumbnails

    func prepareFilterThumbnails() {

        guard let originalImage,
              let photoID,
              isEditorActive,
              !isLoading,
              /// 썸네일 생성 도중 동일한 요청 들어오는 것 방지
              !isGeneratingThumbnails else {

            return
        }

        /*
        /// 캐시 확인
        /// 이미 모든 썸네일이 준비되어 있다면 새로운 작업 생성 X
        guard filterThumbnails.count
                != PhotoFilter.allCases.count else {

            return
        }*/
        
        guard !hasCompleteThumbnailCache else {
            
            return
        }

        thumbnailErrorMessage = nil

        let requestID = UUID()

        let engine = thumbnailEngine

        let maxPixelSize = thumbnailMaxPixelSize

        activeThumbnailID = requestID

        isGeneratingThumbnails = true

        thumbnailTask = Task { [weak self] in

            defer {

                if let self,
                   self.activeThumbnailID == requestID {

                    self.isGeneratingThumbnails = false

                    self.activeThumbnailID = nil

                    self.thumbnailTask = nil
                }
            }

            do {

                let thumbnails = try await engine.generateThumbnails(
                    from: originalImage,
                    maxPixelSize: maxPixelSize
                )

                try Task.checkCancellation()

                /// 오래된 썸네일 결과 방지
                /// Task Cancellation만으로는 모든 이미지 처리 작업이 즉시 종료된다고 보장할 수 없다
                /// 그래서 요청 UUID와 사진 UUID를 추가로 검증
                guard let self,
                      self.activeThumbnailID == requestID,
                      self.photoID == photoID else {

                    return
                }

                self.filterThumbnails = thumbnails

            } catch is CancellationError {

                // 정상적인 작업 취소

            } catch {

                guard !Task.isCancelled,
                      let self,
                      self.activeThumbnailID == requestID,
                      self.photoID == photoID else {

                    return
                }

                self.thumbnailErrorMessage =
                    error.localizedDescription

                #if DEBUG

                print(
                    "Thumbnail generation failed:",
                    error.localizedDescription
                )

                #endif
            }
            
        }
        
    }
    
    // 썸네일 작업 취소 (기존 캐시 제거 X)
    func cancelThumbnailGeneration() {

        activeThumbnailID = nil

        thumbnailTask?.cancel()

        thumbnailTask = nil

        isGeneratingThumbnails = false
        
    }

    // 썸네일 작업 취소 (기존 캐시 체거 O)
    private func invalidateThumbnailCache() {
        
        cancelThumbnailGeneration()

        filterThumbnails.removeAll()

        thumbnailErrorMessage = nil
        
    }

    func retryThumbnailGeneration() {
        
        prepareFilterThumbnails()
        
    }

    func waitForThumbnailGeneration() async {
        
        await thumbnailTask?.value
        
    }
    
    // MARK: - Lifecycle

    func onAppear() {
        
        isEditorActive = true

        resumePendingWork()
        
    }

    func onDisappear() {
        
        isEditorActive = false

        cancelRendering()

        cancelThumbnailGeneration()
        
        cancelCropPreviewPreparation()
        
    }

    /// 이 메서드는 무조건 모든 작업을 다시 실행시키지 않는다
    ///     현재 상태                                   처리 방식
    ///     사진 없음                                   아무 작업도 하지 않음
    ///     사진 로딩 중                               대기
    ///     메인 이미지 최신 상태                 기존 결과 재사용
    ///     메인 이미지 이전 상태                 렌더링 재개
    ///     렌더링 진행 중                           중복 요청 방지
    ///     썸네일 캐시 존재                        캐시 재사용
    ///     Filters 탭에서 썸네일 미생성      썸네일 생성
    ///     렌더링 또는 썸네일 오류 발생       해당 작업은 사용자 Retry 대기
    /// 오류가 발생한 작업까지 자동으로 반복 실행하지 않도록 오류 상태도 확인
    private func resumePendingWork() {

        guard isEditorActive,
              hasImage,
              !isLoading
        else {
            return
        }

        /// 일반 이미지 렌더링 복구
        if !isPreviewUpToDate,
           !isRendering,
           renderingErrorMessage == nil {

            requestRendering()
        }

        /// 필터 썸네일 작업 복구
        if selectedTool == .filters,
           thumbnailErrorMessage == nil {

            prepareFilterThumbnails()
        }
        
        /// Crop Preview 작업 복구
        if isCropping,
           !isCropPreviewUpToDate,
           !isPreparingCropPreview,
           cropPreviewErrorMessage == nil {
            
            prepareCropPreview()
        }
        
    }
    
    // MARK: - Transform State Management
    
    /// 이번 코드에서는 Closure를 통해 editState에 어떤 변경을 적용할지 전달하는 것이다
    /// inout을 사용해 상태 변경 전후의 비교, 이미지 존재 여부 검사, 렌더링 요청 등의 공통 로직을 한곳에서 관리할 수 있다
    private func updateTransform(_ update: (inout PhotoEditState) -> Void) {
        
        guard hasImage, !isLoading, !isCropping else {
            return
        }
        
        let previousState = editState
        
        update(&editState)
        
        guard previousState != editState else {
            return
        }
        
        requestRendering()
        
    }
    
    // MARK: - Rotation
    
    func rotateClockwise() {
        
        updateTransform {
            $0.rotateClockwise()
        }
        
    }
    
    func rotateCounterClockwise() {
        
        updateTransform {
            $0.rotateCounterClockwise()
        }
        
    }
    
    func updateStraightenAngle(_ angle: Double) {
        
        updateTransform { state in
            
            state.setDisplayStraightenAngle(angle)
        }
        
    }
    
    // MARK: - Reflection
    
    func toggleHorizontalFlip() {
        
        updateTransform {
            $0.toggleHorizontalFlip()
        }
        
    }
    
    func toggleVerticalFlip() {
        
        updateTransform {
            $0.toggleVerticalFlip()
        }
        
    }
    
    // MARK: - Rotation Reset
    
    func resetStraighten() {
        
        updateTransform {
            $0.resetStraighten()
        }
        
    }
    
    func resetRotationAndFlip() {
        
        updateTransform {
            $0.resetRotationAndFlip()
        }
        
    }
    
    // MARK: - Crop Session Management
    
    /// Crop 편집 세선을 시작한다
    func beginCropEditing() {
        
        /// 1. Crop 편집 가능 여부 확인
        guard hasImage,
              isEditorActive,
              !isLoading,
              /// 중복 실행 방지
              /// 이미 Crop 편집 중인데 beginCropEditing()이 다시 호출되면 현재 Draft 상태가 초기화될 수 있다
              /// 이를 방지하기 위해 기존 세션이 없는 경우에만 새로운 세션을 생성한다
              !isCropping
        else {
            return
        }
        
        /// 2. 이전 Tool 저장
        previousToolBeforeCrop = selectedTool == .crop ? .adjust : selectedTool
        
        /// 3. 현재 확장된 Crop 영역을 기반으로 새로운 편집 Session 생성
        /// 기존 Crop 영역을 전달하는 이유
        /// - 처음 Crop 편집을 시작할 때 .identity가 전달된다
        /// - 하지만 이미 Crop이 적용된 사진을 다시 편집하는 경우에는 이전 Crop 영역이 전달되어야 한다
        /// - 이렇게 하면 기존 Crop을 다시 수정하거나 확장할 수 있다
        /// - 단 실제 Canvas에서는 Crop이 적용되기 전의 이미지가 표시되어야 정상적으로 동작한다
        cropSession = PhotoCropSession(
            cropRect: editState.transform.cropRect
        )
        
        /// 4. Crop Tool 활성화
        selectedTool = .crop
        
        /// 5. Crop이 적용되지 않은 Preview 준비
        /// Crop을 제외한 편집 이미지 준비
        prepareCropPreview()
        
    }
    
    /// Crop Overlay에서 변경된 영역을 반영한다
    func updateDraftCropRect(
        _ cropRect: PhotoCropRect
    ) {
        
        /// 왜 지역 변수로 복사하나?
        /// - PhotoCropSession은 Struct 이므로 Value Type이다
        /// - 현재 Session을 지역 변수로 가져오고 해당 값을 변경한 뒤 다시 저장하는 방식이다
        /// - 이렇게 하면 상태 변경 전후를 비교하기 쉽고, 실제 변경이 발생했을 떄만 Observable 프로퍼티에 값을 할당할 수 있다
        guard canInteractWithCrop,
              var session = cropSession
        else {
            return
        }
        
        session.updateCropRect(cropRect)
        
        guard session != cropSession else {
            return
        }
        
        cropSession = session
        
    }
    
    /// 현재 Crop 편집 세션의 비율을 변경한다
    /// ViewModel에서는 직접 비율 계산을 수행하지 않는다
    /// Session에 사용자 입력을 전달하고 변경된 상태를 저장하는 역할만 수행한다
    func selectCropAspectRatio(
        _ aspectRatio: PhotoCropAspectRatio
    ) {
        
        guard canInteractWithCrop,
              let imageSize = cropPreviewImageSize,
              var session = cropSession
        else {
            return
        }
        
        session.selectAspectRatio(
            aspectRatio,
            in: imageSize
        )
        
        guard session != cropSession else {
            return
        }
        
        cropSession = session
        
    }
    
    /// 현재 Draft Crop 상태를 초기화한다
    /// 여기서는 requestRendering()을 호출하면 안된다
    /// Reset은 아직 실제 이미지에 적용된 편집 상태를 변경하는 동작이 아니기 떄문이다
    /// 기존 editState.transform.cropRect도 변경하지 않아야 한다
    func resetCrop() {
        
        guard canInteractWithCrop,
              var session = cropSession
        else {
            return
        }
        
        session.reset()
        
        guard session != cropSession else {
            return
        }
        
        cropSession = session
        
    }
    
    /// 현재 Crop 편집을 취소한다
    func cancelCrop() {
        
        guard isCropping else {
            return
        }
        
        finishCropEditing()
        
    }
    
    /// 현재 Draft Crop 영역을 실제 편집 상태에 반영한다
    func applyCrop() {

        /// 1. Crop 적용 가능 여부 확인
        guard canInteractWithCrop,
              let session = cropSession,
              hasImage
        else {
            return
        }

        /// 2. 변경 사항이 없는 경우
        // 실제 변경 사항이 없는 경우
        // 렌더링 없이 편집 세션만 종료한다
        guard session.hasChanges else {
            
            finishCropEditing()

            return
            
        }

        /// 3. 확장할 Crop 영역 Snapshot
        let cropRect = session.draftCropRect

        /// 4. Crop Session 종료
        finishCropEditing()

        /// 5. 확장된 편집 상태에 Crop 적용
        // 실제 편집 상태 변경
        updateTransform { state in
            state.setCropRect(cropRect)
        }
        
    }
    
    // MARK: - Crop Preview Rendering
    
    /// Crop을 제외한 편집 이미지를 준비한다
    func prepareCropPreview() {
        
        /// 1. Preview 생성 가능 여부 확인
        guard let originalImage,
              let photoID,
              isCropping,
              isEditorActive,
              !isLoading,
              !isPreparingCropPreview
        else {
            return
        }
        
        /// 2. 기존 Preview 재사용
        guard !isCropPreviewUpToDate else {
            return
        }
        
        /// 3. 이전 요청 및 결과 초기화
        invalidateCropPreview()
        
        /// 4. 현재 편집 상태 Snapshot 생성
        let previewState = uncroppedEditState
        
        /// 5. Identity 최적화
        if previewState.isIdentity {
            
            uncroppedPreviewImage = originalImage
            
            lastCropPreviewState = previewState
            
            return
            
        }
        
        /// 6. 기존 렌더링 결과 재사용
        /// 여기서 단순히 editedImage != nil만 확인하면 안된다
        /// 현재 표시 중인 이미지가 이전 편집 상태의 결과일 수도 있기 때문이다
        /// lastRenderedState == previewState를 검증해야 정확한 이미지를 재사용할 수 있다
        if let editedImage,
           lastRenderedState == previewState {
            
            /// UIImage는 Class이기 때문에 일반적으로 동일한 UIImage 객체에 대한 참조를 저장하는 것이다
            /// 새로운 비트맵 전체를 복사하는 것이 아니므로 불필요한 메모리 사용을 줄일 수 있다
            /// 다만 실제로 별도 렌더링을 실행하는 경우에는 새로운 이미지 버퍼가 생성될 수 있다
            ///     이미지 해상도                         RGBA 8-bit 비압축 버퍼 하나의 크기
            ///     1920x1080                          약 7.9MiB
            ///     4000 × 3000                      약 45.8 MiB
            ///     6000 × 4000                      약 91.6 MiB
            ///     8000 × 6000                      약 183.1 MiB
            /// 실제 메모리 사용량은 이미지 디코딩, 픽셀 포맥, Core Image 내부 버퍼 등에 따라 달라질 수 있다
            /// 따라서 Crop 편집이 종료되면 불필요한 Preview 참조를 제거하도록 구현해야 한다
            uncroppedPreviewImage = editedImage
            
            lastCropPreviewState = previewState
            
            return
            
        }
        
        /// 7. 비동기 렌더링 요청 준비
        let requestID = UUID()
        
        let engine = editingEngine
        
        activeCropPreviewID = requestID
        
        isPreparingCropPreview = true
        
        /// 8. Crop Preview 렌더링
        cropPreviewTask = Task { [weak self] in
            
            defer {
                
                if let self,
                   self.activeCropPreviewID == requestID {
                    
                    self.isPreparingCropPreview = false
                    
                    self.activeCropPreviewID = nil
                    
                    self.cropPreviewTask = nil
                }
                
            }
            
            do {
                
                try Task.checkCancellation()
                
                let result = try await engine.render(
                    image: originalImage,
                    state: previewState
                )
                
                try Task.checkCancellation()
                
                /// 9. 최신 요청 및 편집 상태 검증
                guard let self,
                      self.activeCropPreviewID == requestID,
                      self.photoID == photoID,
                      self.isEditorActive,
                      self.isCropping,
                      !self.isLoading,
                      self.uncroppedEditState == previewState else {
                    return
                }
                
                /// 10. Preview 결과 반영
                self.uncroppedPreviewImage = result
                
                self.lastCropPreviewState = previewState
                
            } catch is CancellationError {
                
                // 정상적인 작업 취소
                
            } catch {
                
                guard !Task.isCancelled,
                      let self,
                      self.activeCropPreviewID == requestID,
                      self.photoID == photoID,
                      self.isEditorActive,
                      self.isCropping,
                      !self.isLoading,
                      self.uncroppedEditState == previewState else {
                    return
                }
                
                self.cropPreviewErrorMessage =
                error.localizedDescription
                
                #if DEBUG
                
                print(
                    "Crop preview rendering failed:",
                    error.localizedDescription
                )
                
                #endif
                
            }
            
        }
            
    }
    
    /// Crop Preview 작업을 취소한다
    /// 기존에 생성된 Preview는 유지한다
    func cancelCropPreviewPreparation() {
        
        activeCropPreviewID = nil
        
        cropPreviewTask?.cancel()
        
        cropPreviewTask = nil
        
        isPreparingCropPreview = false
        
    }
    
    /// Crop Preview 작업과 생성된 결과를 모두 제거한다
    private func invalidateCropPreview() {
        
        cancelCropPreviewPreparation()
        
        uncroppedPreviewImage = nil
        
        lastCropPreviewState = nil
        
        cropPreviewErrorMessage = nil
        
    }
    
    func retryCropPreviewPreparation() {
        prepareCropPreview()
    }

    func clearCropPreviewError() {
        cropPreviewErrorMessage = nil
    }
    
    /// 테스트용 대기 메서드
    func waitForCropPreviewPreparation() async {
        await cropPreviewTask?.value
    }
    
    /// Crop 편집 Session을 종료하고 이전 Tool로 복귀한다
    private func finishCropEditing() {
        
        /// 1. 복귀할 Tool 확인
        let restoredTool = previousToolBeforeCrop ?? .adjust
        
        /// 2. Crop Session 종료
        cropSession = nil
        
        /// 3. Preview 작업 및 리소스 정리
        invalidateCropPreview()
        
        /// 4. 이전 Tool 정보 초기화
        previousToolBeforeCrop = nil
        
        /// 5. 이전 편집 Tool 복귀
        selectTool(
            restoredTool == .crop
                ? .adjust
                : restoredTool
        )
        
    }
    
}
