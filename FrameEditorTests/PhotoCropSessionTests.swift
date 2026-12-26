//
//  PhotoCropSessionTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/27/26.
//

import Foundation
import CoreGraphics
import Testing

@testable import FrameEditor

@Suite("Photo Crop Session Tests")
struct PhotoCropSessionTests {

    private let imageSize = CGSize(
        width: 400,
        height: 300
    )

    private let existingCrop = PhotoCropRect(
        x: 0.25,
        y: 0.25,
        width: 0.5,
        height: 0.5
    )

    private let tolerance: CGFloat = 0.000001
    
    @Test("Crop session starts with identity state")
    func initialSessionState() {

        let session = PhotoCropSession()

        #expect(session.initialCropRect.isIdentity)

        #expect(session.draftCropRect.isIdentity)

        #expect(session.selectedAspectRatio == .free)

        #expect(!session.hasChanges)

        #expect(!session.canReset)

        #expect(!session.canApply)
    }
    
    @Test("Crop session preserves existing crop")
    func beginsWithExistingCrop() {

        let session = PhotoCropSession(
            cropRect: existingCrop
        )

        #expect(
            session.initialCropRect == existingCrop
        )

        #expect(
            session.draftCropRect == existingCrop
        )

        #expect(session.selectedAspectRatio == .free)

        #expect(!session.hasChanges)

        #expect(session.canReset)

        #expect(!session.canApply)
    }
    
    @Test("Updating draft crop preserves initial crop")
    func updatesDraftCrop() {

        var session = PhotoCropSession()

        session.updateCropRect(existingCrop)

        #expect(session.initialCropRect.isIdentity)

        #expect(
            session.draftCropRect == existingCrop
        )

        #expect(session.hasChanges)

        #expect(session.canReset)

        #expect(session.canApply)
    }
    
    @Test("Updating with identical crop preserves session")
    func identicalCropUpdate() {

        var session = PhotoCropSession(
            cropRect: existingCrop
        )

        let previousSession = session

        session.updateCropRect(existingCrop)

        #expect(session == previousSession)

        #expect(!session.hasChanges)
    }
    
    @Test(
        "Crop session applies selected aspect ratio",
        arguments: PhotoCropAspectRatio.allCases.filter {
            $0.isFixed
        }
    )
    func selectsFixedAspectRatio(
        aspectRatio: PhotoCropAspectRatio
    ) throws {

        var session = PhotoCropSession()

        session.selectAspectRatio(
            aspectRatio,
            in: imageSize
        )

        let rect = PhotoCropInteraction.screenRect(
            from: session.draftCropRect,
            in: imageSize
        )

        let expectedRatio = try #require(
            aspectRatio.ratio(for: imageSize)
        )

        #expect(
            session.selectedAspectRatio == aspectRatio
        )

        #expect(
            abs(rect.width / rect.height - expectedRatio)
                < tolerance
        )

        #expect(session.initialCropRect.isIdentity)

        #expect(session.canReset)
    }
    
    @Test("Selecting free preserves current crop region")
    func selectsFreeAspectRatio() {

        var session = PhotoCropSession()

        session.selectAspectRatio(
            .square,
            in: imageSize
        )

        let previousCrop = session.draftCropRect

        session.selectAspectRatio(
            .free,
            in: imageSize
        )

        #expect(session.selectedAspectRatio == .free)

        #expect(
            session.draftCropRect == previousCrop
        )

        #expect(session.hasChanges)
    }
    
    @Test("Selecting identical aspect ratio preserves session")
    func selectsSameAspectRatio() {

        var session = PhotoCropSession()

        session.selectAspectRatio(
            .sixteenNine,
            in: imageSize
        )

        let previousSession = session

        session.selectAspectRatio(
            .sixteenNine,
            in: imageSize
        )

        #expect(session == previousSession)
    }
    
    @Test("Reset restores identity draft and free ratio")
    func resetsDraftState() {

        var session = PhotoCropSession()

        session.selectAspectRatio(
            .square,
            in: imageSize
        )

        session.reset()

        #expect(session.draftCropRect.isIdentity)

        #expect(session.selectedAspectRatio == .free)

        #expect(!session.hasChanges)

        #expect(!session.canReset)

        #expect(!session.canApply)
    }
    
    @Test("Reset preserves initial applied crop")
    func resetPreservesInitialCrop() {

        var session = PhotoCropSession(
            cropRect: existingCrop
        )

        session.reset()

        #expect(
            session.initialCropRect == existingCrop
        )

        #expect(session.draftCropRect.isIdentity)

        #expect(session.selectedAspectRatio == .free)

        #expect(session.hasChanges)

        #expect(!session.canReset)

        #expect(session.canApply)
    }
    
    @Test("Ratio-only changes do not require applying crop")
    func ratioOnlyChange() {

        let squareImageSize = CGSize(
            width: 400,
            height: 400
        )

        var session = PhotoCropSession()

        session.selectAspectRatio(
            .square,
            in: squareImageSize
        )

        #expect(session.selectedAspectRatio == .square)

        #expect(session.draftCropRect.isIdentity)

        #expect(!session.hasChanges)

        #expect(session.canReset)

        #expect(!session.canApply)
    }
    
    @Test("Restoring initial crop clears pending changes")
    func restoresInitialCrop() {

        var session = PhotoCropSession(
            cropRect: existingCrop
        )

        session.updateCropRect(.identity)

        #expect(session.hasChanges)

        session.updateCropRect(existingCrop)

        #expect(!session.hasChanges)

        #expect(!session.canApply)
    }
    
    @Test(
        "Invalid image size preserves crop session",
        arguments: [
            CGSize.zero,
            CGSize(width: 0, height: 300),
            CGSize(width: 400, height: 0),
            CGSize(width: -400, height: 300),
            CGSize(width: CGFloat.infinity, height: 300),
            CGSize(width: 400, height: CGFloat.nan)
        ]
    )
    func invalidImageSize(
        size: CGSize
    ) {

        var session = PhotoCropSession()

        let previousSession = session

        session.selectAspectRatio(
            .square,
            in: size
        )

        #expect(session == previousSession)
    }
    
    @Test("Copied crop sessions remain independent")
    func sessionValueSemantics() {

        let originalSession = PhotoCropSession()

        var copiedSession = originalSession

        copiedSession.updateCropRect(existingCrop)

        #expect(
            originalSession.draftCropRect.isIdentity
        )

        #expect(!originalSession.hasChanges)

        #expect(
            copiedSession.draftCropRect == existingCrop
        )

        #expect(copiedSession.hasChanges)
    }
    
}
