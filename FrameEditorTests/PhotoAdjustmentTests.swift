//
//  PhotoAdjustmentTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/8/26.
//

import Foundation
import Testing
@testable import FrameEditor

@Suite("PhotoAdjustment Tests")
struct PhotoAdjustmentTests {
    
    // MARK: - Default State
    
    @Test("Default adjustment is identity")
    func defaultState() {
        
        let adjustment = PhotoAdjustment()
        
        #expect(adjustment.brightness == 0.0)
        
        #expect(adjustment.contrast == 1.0)
        
        #expect(adjustment.saturation == 1.0)
        
        #expect(adjustment.isIdentity)
        
    }
    
    // MARK: - Update
    
    @Test("Adjustment value can be updated")
    func updateValue() {
        
        var adjustment = PhotoAdjustment()
        
        adjustment.setValue(
            0.5,
            for: .brightness
        )
        
        #expect(adjustment.brightness == 0.5)
        
        #expect(adjustment.contrast == 1.0)
        
        #expect(!adjustment.isIdentity)
        
    }
    
    // MARK: - Clamping
    
    @Test(
        "Adjustment value stays within range",
        arguments: PhotoAdjustmentType.allCases
    )
    func clampValue(type: PhotoAdjustmentType) {
        
        var adjustment = PhotoAdjustment()
        
        adjustment.setValue(
            type.range.upperBound + 10,
            for: type
        )
        
        #expect(
            adjustment.value(for: type) == type.range.upperBound
        )
        
        adjustment.setValue(
            type.range.upperBound - 10,
            for: type
        )
        
        #expect(
            adjustment.value(for: type) == type.range.lowerBound
        )
        
    }
    
    // MARK: - Initializer Validation
    @Test("Initializer validates adjustment values")
    func validateInitializer() {
        
        let adjustment = PhotoAdjustment(
            brightness: 10.0,
            contrast: -5.0,
            saturation: 100.0
        )
        
        #expect(adjustment.brightness == 1.0)
        
        #expect(adjustment.contrast == 0.5)
        
        #expect(adjustment.saturation == 2.0)
        
    }
    
    // MARK: Invalid Value
    
    @Test(
        "Non-finite values return default value",
        arguments: PhotoAdjustmentType.allCases
    )
    func invalidValue(type: PhotoAdjustmentType) {
        
        var adjustment = PhotoAdjustment()
        
        let invalidValues: [Float] = [
            .nan,
            .infinity,
            -.infinity
        ]
        
        for value in invalidValues {
            
            adjustment.setValue(
                value,
                for: type
            )
            
            #expect(
                adjustment.value(for: type) == type.defaultValue
            )
            
        }
        
    }
    
    @Test("Single adjustment can be reset")
    func resetSingleAdjustment() {
        
        var adjustment = PhotoAdjustment(
            brightness: 0.5,
            contrast: 1.5,
            saturation: 0.5
        )
        
        adjustment.reset(.brightness)
        
        #expect(adjustment.brightness == 0.0)
        
        #expect(adjustment.contrast == 1.5)
        
        #expect(adjustment.saturation == 0.5)
    }
    
    @Test("All adjustments can be reset")
    func resetAllAdjustments() {
        
        var adjustment = PhotoAdjustment(
            brightness: 0.5,
            contrast: 1.5,
            saturation: 0.5
        )
        
        adjustment.resetAll()
        
        #expect(adjustment == .identity)
        
        #expect(adjustment.isIdentity)
    }
    
    // MARK: - Value Semantics
    
    @Test("Copied adjustment preserves previous values")
    func valueSemantics() {
        
        var adjustment = PhotoAdjustment(
            brightness: 0.25
        )
        
        let previousAdjustment = adjustment
        
        adjustment.setValue(
            0.75,
            for: .brightness
        )
        
        #expect(previousAdjustment.brightness == 0.25)
        
        #expect(adjustment.brightness == 0.75)
        
        #expect(previousAdjustment != adjustment)
    }
    
    // MARK: - Codable
    
    @Test("Adjustment supports JSON round trip")
    func codableRoundTrip() throws {
        
        let original = PhotoAdjustment(
            brightness: 0.25,
            contrast: 1.5,
            saturation: 0.75
        )
        
        let data = try JSONEncoder().encode(original)
        
        let decoded = try JSONDecoder().decode(
            PhotoAdjustment.self,
            from: data
        )
        
        #expect(decoded == original)
    }
    
    @Test("Decoded adjustment validates values")
    func decodeInvalidValues() throws {
        
        let json = """
            {
                "brightness": 100.0,
                "contrast": -5.0,
                "saturation": 10.0
            }
            """
        
        let decoded = try JSONDecoder().decode(
            PhotoAdjustment.self,
            from: Data(json.utf8)
        )
        
        #expect(decoded.brightness == 1.0)
        
        #expect(decoded.contrast == 0.5)
        
        #expect(decoded.saturation == 2.0)
    }
    
    @Test("Missing properties use default values")
    func decodeMissingProperties() throws {
        
        let json = """
            {
                "brightness": 0.5
            }
            """
        
        let decoded = try JSONDecoder().decode(
            PhotoAdjustment.self,
            from: Data(json.utf8)
        )
        
        #expect(decoded.brightness == 0.5)
        
        #expect(decoded.contrast == 1.0)
        
        #expect(decoded.saturation == 1.0)
    }
    
    
}
