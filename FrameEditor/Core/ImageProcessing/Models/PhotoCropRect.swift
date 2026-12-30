//
//  PhotoCropRect.swift
//  FrameEditor
//
//  Created by 이머영 on 12/18/26.
//

import Foundation
import CoreGraphics

nonisolated struct PhotoCropRect: Codable, Equatable, Sendable {
    
    /// CGRect를 직접 저장하지 않는 이유
    /// Crop이 항상 다음 조건을 만족하도록 하기 위해
    ///     - 0 <= x, y < 1
    ///     - 0 < width, height <= 1
    ///     - x + width <= 1
    ///     - y + height <= 1
    /// 일반적인 CGRect는 이러한 조건을 보장하지 않는다
    /// 그래서 별도의 PhotoCropRect 모델을 만들고 생성자에게 유효성을 검사한다
    ///
    /// 잘못된 Crop 영역 처리
    /// 이미지 영역을 일부 벗어난 경우에는 이미지 내부와 겹치는 영역만 유지하고, 완전히 벗어나거나 유효하지 않은 경우에는 Identity로 복구하도록 설계
    
    private(set) var x: Double
    
    private(set) var y: Double
    
    private(set) var width: Double
    
    private(set) var height: Double
    
    init(
        x: Double = 0,
        y: Double = 0,
        width: Double = 1,
        height: Double = 1
    ) {
        
        guard
            x.isFinite,
            y.isFinite,
            width.isFinite,
            height.isFinite,
            width > 0,
            height > 0
        else {
            
            self.x = 0
            self.y = 0
            self.width = 1
            self.height = 1
            
            return
            
        }
        
        let minX = max(0, x)
        let minY = max(0, y)
        
        let maxX = min(1, x + width)
        let maxY = min(1, y + height)
        
        guard
            maxX > minX,
            maxY > minY
        else {
            
            self.x = 0
            self.y = 0
            self.width = 1
            self.height = 1
            
            return
            
        }
        
        self.x = minX
        self.y = minY
        self.width = maxX - minX
        self.height = maxY - minY
        
    }
    
    static let identity = PhotoCropRect()
    
    var isIdentity: Bool {
        
        self == Self.identity
        
    }
    
    var normalizedRect: CGRect {
        
        CGRect(
            x: x,
            y: y,
            width: width,
            height: height
        )
        
    }
    
}

extension PhotoCropRect {

    /// Codable의 자동 디코딩은 일반 생성자를 호출하지 않는다
    /// 따라서 저장된 프로젝트를 복원할 때도 유효성 검사를 수행하려면 init(from:)을 직접 구현해야 한다
    /// 이렇게 하면 JSON에서 복원할 떄도 동일한 유효성 검사 로직을 재사용할 수 있다.
    private enum CodingKeys: String, CodingKey {
        
        case x
        case y
        case width
        case height
        
    }
    
    init(from decoder: Decoder) throws {
        
        let container = try decoder.container(
            keyedBy: CodingKeys.self
        )
        
        let x = try container.decode(
            Double.self,
            forKey: .x
        )
        
        let y = try container.decode(
            Double.self,
            forKey: .y
        )
        
        let width = try container.decode(
            Double.self,
            forKey: .width
        )
        
        let height = try container.decode(
            Double.self,
            forKey: .height
        )
        
        self.init(
            x: x,
            y: y,
            width: width,
            height: height
        )
        
    }
    
}

// MARK: - Coordinate Transformation

extension PhotoCropRect {
    
    /// Crop 영역을 시계 방향으로 90도 회전한다
    func rotatedClockwise() -> PhotoCropRect {
        
        guard !isIdentity else {
            return self
        }
        
        return PhotoCropRect(
            x: 1.0 - y - height,
            y: x,
            width: height,
            height: width
        )
        
    }
    
    /// Crop 영역을 반시계 방향으로 90도 회전한다
    func rotatedCounterClockwise() -> PhotoCropRect {
        
        guard !isIdentity else {
            return self
        }
        
        return PhotoCropRect(
            x: y,
            y: 1.0 - x - width,
            width: height,
            height: width
        )
        
    }
    
    /// Crop 영역을 좌우 반전한다
    func flippedHorizontally() -> PhotoCropRect {
        
        guard !isIdentity else {
            return self
        }
        
        return PhotoCropRect(
            x: 1.0 - x - width,
            y: y,
            width: width,
            height: height
        )
        
    }
    
    /// Crop 영역을 상하 반전한다.
    func flippedVertically() -> PhotoCropRect {
        
        guard !isIdentity else {
            return self
        }
        
        return PhotoCropRect(
            x: x,
            y: 1.0 - y - height,
            width: width,
            height: height
        )
        
    }
    
}
