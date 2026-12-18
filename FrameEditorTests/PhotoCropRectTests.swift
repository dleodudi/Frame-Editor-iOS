//
//  PhotoCropRectTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/18/26.
//

import Foundation
import Testing

@testable import FrameEditor

@Suite("PhotoCropRect Tests")
struct PhotoCropRectTests {

    @Test("Identity crop represents full image")
    func identityCrop() {

        let crop = PhotoCropRect.identity

        #expect(crop.x == 0)
        #expect(crop.y == 0)
        #expect(crop.width == 1)
        #expect(crop.height == 1)
        #expect(crop.isIdentity)
    }

    @Test("Valid crop values are preserved")
    func validCrop() {

        let crop = PhotoCropRect(
            x: 0.25,
            y: 0.25,
            width: 0.5,
            height: 0.5
        )

        #expect(crop.x == 0.25)
        #expect(crop.y == 0.25)
        #expect(crop.width == 0.5)
        #expect(crop.height == 0.5)

        #expect(!crop.isIdentity)
    }

    @Test("Crop is clipped to image boundaries")
    func clampsCrop() {

        let crop = PhotoCropRect(
            x: 0.75,
            y: 0.75,
            width: 0.5,
            height: 0.5
        )

        #expect(crop.width == 0.25)
        #expect(crop.height == 0.25)
    }

    @Test("Negative origin is clipped")
    func clipsNegativeOrigin() {

        let crop = PhotoCropRect(
            x: -0.25,
            y: -0.25,
            width: 0.5,
            height: 0.5
        )

        #expect(crop.x == 0)
        #expect(crop.y == 0)
        #expect(crop.width == 0.25)
        #expect(crop.height == 0.25)
    }

    @Test("Invalid crop restores identity")
    func invalidCrop() {

        let crop = PhotoCropRect(
            x: 0,
            y: 0,
            width: -1,
            height: 0
        )

        #expect(crop.isIdentity)
    }

    @Test("Crop outside image restores identity")
    func outsideCrop() {

        let crop = PhotoCropRect(
            x: 2,
            y: 2,
            width: 0.5,
            height: 0.5
        )

        #expect(crop.isIdentity)
    }

    @Test("Non-finite crop restores identity")
    func nonFiniteCrop() {

        let crop = PhotoCropRect(
            x: .nan,
            y: 0,
            width: 1,
            height: 1
        )

        #expect(crop.isIdentity)
    }

    @Test("Crop survives Codable round trip")
    func codableRoundTrip() throws {

        let crop = PhotoCropRect(
            x: 0.25,
            y: 0.25,
            width: 0.5,
            height: 0.5
        )

        let data = try JSONEncoder().encode(crop)

        let decoded = try JSONDecoder().decode(
            PhotoCropRect.self,
            from: data
        )

        #expect(decoded == crop)
    }

    @Test("Decoded crop is validated")
    func validatesDecodedCrop() throws {

        let json = """
        {
            "x": 0.75,
            "y": 0.75,
            "width": 0.5,
            "height": 0.5
        }
        """

        let crop = try JSONDecoder().decode(
            PhotoCropRect.self,
            from: Data(json.utf8)
        )

        #expect(crop.width == 0.25)
        #expect(crop.height == 0.25)
    }
    
}
