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
    
//    init(
//        imageLoader: any PhotoImageLoading = PhotoImageLoader()
//    ) {
//        self.imageLoader = imageLoader
//    }
    
    init(
        imageLoader: (any PhotoImageLoading)? = nil
    ) {
        self.imageLoader = imageLoader ?? PhotoImageLoader()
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
        displayImage != nil && !isLoading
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
        
        adjustment.setValue(
            value,
            for: type
        )
        
    }
    
    func resetAdjustment(_ type: PhotoAdjustmentType) {
        
        guard hasImage, !isLoading else {
            return
        }
        
        adjustment.reset(type)
        
    }
    
    func resetAllAdjustments() {
        
        guard hasImage, !isLoading else {
            return
        }
        
        adjustment.resetAll()
        
    }
    
    // MARK: - Photo Loading
    
    func loadPhoto(
        from source: any PhotoImageSource
    ) async {
        
        guard !Task.isCancelled else {
            return
        }
        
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
    
}
