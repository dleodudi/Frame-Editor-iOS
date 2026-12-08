//
//  PhotoImageSource.swift
//  FrameEditor
//
//  Created by 이머영 on 12/8/26.
//

import Foundation
import SwiftUI
import PhotosUI

/// 기존에는 이미지 로더가 PhotosPickerItem이라는 구체적인 타입에 의존했다
/// 이제는 다음 Protocol을 통해 데이터를 불러올 수 있다
/// 이미지 데이터가 어디에서 오는지는 중요하지 않다
/// loadData()를 제공하는 타입이라면 이미지 로더에서 사용할 수 있다
/// 기존 타입인 PhotosPickerItem에 extension을 활용하여 채택시킨 것도 기억
///     Swift의 Protocol Oriented Programming을 활용
@MainActor
protocol PhotoImageSource {
    
    func loadData() async throws -> Data?
    
}

// MARK: - PhotosPickerItem

extension PhotosPickerItem: PhotoImageSource {
    
    @MainActor
    func loadData() async throws -> Data? {
        
        try await loadTransferable(type: Data.self)
        
    }
    
}
