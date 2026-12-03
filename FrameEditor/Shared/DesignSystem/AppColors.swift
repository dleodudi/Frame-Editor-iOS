//
//  AppColors.swift
//  FrameEditor
//
//  Created by 이머영 on 12/4/26.
//

// MAKR: - 공통 색상 및 그라데이션

import SwiftUI

enum AppColors {

    // MARK: - Background

    static let background = Color(hex: 0x101114)
    static let surface = Color(hex: 0x1C1D22)
    static let card = Color(hex: 0x292B33)

    // MARK: - Accent

    static let accent = Color(hex: 0x8B80F8)
    static let accentDark = Color(hex: 0x6246C7)

    // MARK: - Text

    static let primaryText = Color(hex: 0xF5F5F7)
    static let secondaryText = Color(hex: 0x9497A1)

    // MARK: - Border

    static let divider = Color(hex: 0x34363E)

    // MARK: - Semantic Colors

    static let success = Color(hex: 0x34C759)
    static let error = Color(hex: 0xFF453A)

    // MARK: - Gradient

    static let primaryGradient = LinearGradient(
        colors: [accent, accentDark],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
}

private extension Color {

    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0
        )
    }
    
}
