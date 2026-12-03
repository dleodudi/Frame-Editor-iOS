//
//  AppTypography.swift
//  FrameEditor
//
//  Created by 이머영 on 12/4/26.
//

// MARK: - 공통 폰트 크기 및 굵기

import SwiftUI

enum AppTypography {

    static let largeTitle = Font.system(
        size: 28,
        weight: .bold
    )

    static let title = Font.system(
        size: 22,
        weight: .semibold
    )

    static let sectionTitle = Font.system(
        size: 18,
        weight: .semibold
    )

    static let headline = Font.system(
        size: 16,
        weight: .semibold
    )

    static let body = Font.system(
        size: 15,
        weight: .regular
    )

    static let caption = Font.system(
        size: 12,
        weight: .regular
    )

    static let small = Font.system(
        size: 11,
        weight: .regular
    )
    
}
