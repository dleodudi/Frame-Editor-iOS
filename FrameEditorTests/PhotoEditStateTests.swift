//
//  PhotoEditStateTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/12/26.
//

import Foundation
import Testing

@testable import FrameEditor

@Suite("PhotoEditState Tests")
struct PhotoEditStateTests {
    
    @Test("Initial edit state is identity")
    func initialState() {

        let state = PhotoEditState()

        #expect(state.adjustment.isIdentity)

        #expect(state.filter == .original)

        #expect(state.isIdentity)

        #expect(state == .identity)
    }
    
    @Test("Updating adjustment changes edit state")
    func updateAdjustment() {

        var state = PhotoEditState()

        state.updateAdjustment(
            0.5,
            for: .brightness
        )

        #expect(state.adjustment.brightness == 0.5)

        #expect(state.filter == .original)

        #expect(!state.isIdentity)
    }
    
    @Test(
        "Selecting filter updates identity",
        arguments: PhotoFilter.allCases
    )
    func selectFilter(
        filter: PhotoFilter
    ) {

        var state = PhotoEditState()

        state.selectFilter(filter)

        #expect(state.filter == filter)

        #expect(state.adjustment.isIdentity)

        #expect(
            state.isIdentity == (filter == .original)
        )
    }
    
    @Test("Adjustment and filter coexist")
    func combinedEditing() {

        var state = PhotoEditState()

        state.updateAdjustment(
            0.5,
            for: .brightness
        )

        state.selectFilter(.sepia)

        #expect(state.adjustment.brightness == 0.5)

        #expect(state.filter == .sepia)

        #expect(!state.isIdentity)
    }
    
    @Test("Reset adjustment preserves other effects")
    func resetSingleAdjustment() {

        var state = PhotoEditState()

        state.updateAdjustment(
            0.5,
            for: .brightness
        )

        state.updateAdjustment(
            1.5,
            for: .contrast
        )

        state.selectFilter(.sepia)

        state.resetAdjustment(.brightness)

        #expect(state.adjustment.brightness == 0)

        #expect(state.adjustment.contrast == 1.5)

        #expect(state.filter == .sepia)

        #expect(!state.isIdentity)
    }
    
    @Test("Reset adjustments preserves filter")
    func resetAllAdjustments() {

        var state = PhotoEditState()

        state.updateAdjustment(
            0.5,
            for: .brightness
        )

        state.selectFilter(.noir)

        state.resetAllAdjustments()

        #expect(state.adjustment.isIdentity)

        #expect(state.filter == .noir)

        #expect(!state.isIdentity)
    }
    
    @Test("Reset filter preserves adjustments")
    func resetFilter() {

        var state = PhotoEditState()

        state.updateAdjustment(
            0.5,
            for: .brightness
        )

        state.selectFilter(.vivid)

        state.resetFilter()

        #expect(state.filter == .original)

        #expect(state.adjustment.brightness == 0.5)

        #expect(!state.isIdentity)
    }
    
    @Test("Reset all restores identity")
    func resetAll() {

        var state = PhotoEditState()

        state.updateAdjustment(
            0.5,
            for: .brightness
        )

        state.updateAdjustment(
            1.5,
            for: .contrast
        )

        state.selectFilter(.warm)

        state.resetAll()

        #expect(state == .identity)

        #expect(state.isIdentity)
    }
    
    @Test("Edit state preserves snapshot value")
    func valueSemantics() {

        var state = PhotoEditState()

        state.updateAdjustment(
            0.3,
            for: .brightness
        )

        state.selectFilter(.sepia)

        let snapshot = state

        state.updateAdjustment(
            0.8,
            for: .brightness
        )

        state.selectFilter(.noir)

        #expect(snapshot.adjustment.brightness == 0.3)

        #expect(snapshot.filter == .sepia)

        #expect(state.adjustment.brightness == 0.8)

        #expect(state.filter == .noir)

        #expect(snapshot != state)
    }
    
    @Test("Edit state supports Codable round trip")
    func codableRoundTrip() throws {

        var state = PhotoEditState()

        state.updateAdjustment(
            0.4,
            for: .brightness
        )

        state.updateAdjustment(
            1.5,
            for: .contrast
        )

        state.selectFilter(.warm)

        let data = try JSONEncoder().encode(state)

        let decodedState = try JSONDecoder().decode(
            PhotoEditState.self,
            from: data
        )

        #expect(decodedState == state)
    }
    
    @Test("Transform participates in edit state")
    func transformIntegration() {

        var state = PhotoEditState.identity

        state.rotateClockwise()

        #expect(state.transform.rotation == .ninety)

        #expect(!state.isIdentity)

        #expect(state.adjustment.isIdentity)

        #expect(state.filter == .original)
    }
    
    @Test("Reset transform preserves adjustment and filter")
    func resetTransformPreservesOtherEdits() {

        var state = PhotoEditState.identity

        state.updateAdjustment(
            0.5,
            for: .brightness
        )

        state.selectFilter(.sepia)

        state.rotateClockwise()

        state.toggleHorizontalFlip()

        state.resetTransform()

        #expect(state.transform.isIdentity)

        #expect(state.adjustment.brightness == 0.5)

        #expect(state.filter == .sepia)
    }
    
    @Test("Reset all includes geometric transformations")
    func resetAllIncludingTransform() {

        var state = PhotoEditState.identity

        state.updateAdjustment(
            0.5,
            for: .brightness
        )

        state.selectFilter(.sepia)

        state.rotateClockwise()

        state.toggleHorizontalFlip()

        state.setCropRect(
            PhotoCropRect(
                x: 0.25,
                y: 0.25,
                width: 0.5,
                height: 0.5
            )
        )

        state.resetAll()

        #expect(state.isIdentity)

        #expect(state.adjustment.isIdentity)

        #expect(state.filter.isIdentity)

        #expect(state.transform.isIdentity)
    }
    
    @Test("Legacy edit state decodes with identity transform")
    func decodesLegacyEditState() throws {

        let json = """
        {
            "adjustment": {
                "brightness": 0.5,
                "contrast": 1.0,
                "saturation": 1.0
            },
            "filter": "sepia"
        }
        """

        let state = try JSONDecoder().decode(
            PhotoEditState.self,
            from: Data(json.utf8)
        )

        #expect(state.adjustment.brightness == 0.5)

        #expect(state.filter == .sepia)

        #expect(state.transform.isIdentity)
    }
    
    @Test("Complete edit state survives Codable round trip")
    func completeEditStateRoundTrip() throws {

        var state = PhotoEditState.identity

        state.updateAdjustment(
            0.5,
            for: .brightness
        )

        state.selectFilter(.sepia)

        state.rotateClockwise()

        state.setStraightenAngle(15)

        state.toggleHorizontalFlip()

        state.setCropRect(
            PhotoCropRect(
                x: 0.25,
                y: 0.25,
                width: 0.5,
                height: 0.5
            )
        )

        let data = try JSONEncoder().encode(state)

        let decoded = try JSONDecoder().decode(
            PhotoEditState.self,
            from: data
        )

        #expect(decoded == state)
    }
    
}
