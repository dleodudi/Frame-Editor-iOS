//
//  PhotoFilterOptionView.swift
//  FrameEditor
//
//  Created by 이머영 on 12/13/26.
//

import SwiftUI

struct PhotoFilterOptionView: View {
    
    let filter: PhotoFilter
    
    let thumbnail: UIImage?
    
    let isSelected: Bool
    
    let action: () -> Void
    
    private let thumbnailSize: CGFloat = 76
    
    var body: some View {
        
        Button(action: action) {
            
            VStack(spacing: AppSpacing.xs) {
                
                thumbnailView
                
                titleView
                
//                selectionIndicator
                
            }
            .frame(width: thumbnailSize)
            .contentShape(Rectangle())
            
        }
        .buttonStyle(.plain)
        .accessibilityLabel(filter.title)
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
        
    }
    
}

// MARK: - Components

private extension PhotoFilterOptionView {
    
    var thumbnailView: some View {
        
        ZStack {
            
            RoundedRectangle(
                cornerRadius: AppRadius.md
            )
            .fill(AppColors.card)
            
            if let thumbnail {
                
                Image(uiImage: thumbnail)
                    .resizable()
                    .scaledToFill()
                
            } else {
                
                Image(systemName: "photo")
                    .font(
                        .system(
                            size: 24,
                            weight: .medium
                        )
                    )
                    .foregroundStyle(
                        AppColors.secondaryText
                    )
                
            }
            
        }
        .frame(
            width: thumbnailSize,
            height: thumbnailSize
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppRadius.md
            )
        )
        .overlay {
            
            RoundedRectangle(
                cornerRadius: AppRadius.md
            )
            .strokeBorder(
                isSelected
                    ? AppColors.accent
                    : AppColors.divider,
                lineWidth: isSelected ? 2 : 1
            )
            
        }
        .accessibilityHidden(true)
        
    }
    
    var titleView: some View {
        
        Text(filter.title)
            .font(AppTypography.caption)
            .foregroundStyle(
                isSelected
                    ? AppColors.accent
                    : AppColors.secondaryText
            )
            .lineLimit(1)
            .minimumScaleFactor(0.8)
        
    }
    
    var selectionIndicator: some View {
        
        Circle()
            .fill(
                isSelected
                    ? AppColors.accent
                    : Color.clear
            )
            .frame(
                width: 4,
                height: 4
            )
            .accessibilityHidden(true)
        
    }
    
}

// MARK: - Preview

#Preview {

    HStack(spacing: AppSpacing.md) {

        PhotoFilterOptionView(
            filter: .original,
            thumbnail: nil,
            isSelected: false,
            action: {}
        )

        PhotoFilterOptionView(
            filter: .sepia,
            thumbnail: nil,
            isSelected: true,
            action: {}
        )
    }
    .padding(AppSpacing.md)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
