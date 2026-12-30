//
//  PhotoEditorViewModelTests.swift
//  FrameEditorTests
//
//  Created by 이머영 on 12/8/26.
//

import Foundation
import Testing
import UIKit
@testable import FrameEditor

@Suite("PhotoEditorViewModel Tests")
@MainActor
struct PhotoEditorViewModelTests {

    private func makeImage(
        color: UIColor = .red
    ) -> UIImage {

        let format = UIGraphicsImageRendererFormat()

        format.scale = 1

        let renderer = UIGraphicsImageRenderer(
            size: CGSize(width: 100, height: 100),
            format: format
        )

        return renderer.image { context in

            color.setFill()

            context.fill(
                CGRect(
                    x: 0,
                    y: 0,
                    width: 100,
                    height: 100
                )
            )
        }
    }
    
    @Test("Initial state is empty")
    func initialState() {

        let loader = MockPhotoImageLoader(
            results: []
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        #expect(viewModel.originalImage == nil)

        #expect(viewModel.editedImage == nil)

        #expect(viewModel.displayImage == nil)

        #expect(viewModel.hasImage == false)

        #expect(viewModel.isLoading == false)

        #expect(viewModel.errorMessage == nil)

        #expect(viewModel.selectedTool == .adjust)
    }
    
    @Test("Photo loading succeeds")
    func loadPhotoSuccess() async {

        let image = makeImage()

        let loader = MockPhotoImageLoader(
            results: [.success(image)]
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.originalImage === image)

        #expect(viewModel.displayImage === image)

        #expect(viewModel.hasImage == true)

        #expect(viewModel.isLoading == false)

        #expect(viewModel.errorMessage == nil)

        #expect(loader.loadCallCount == 1)
    }
    
    @Test("Photo loading fails")
    func loadPhotoFailure() async {

        let loader = MockPhotoImageLoader(
            results: [
                .failure(MockPhotoError.loadingFailed)
            ]
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.originalImage == nil)

        #expect(viewModel.hasImage == false)

        #expect(viewModel.isLoading == false)

        #expect(
            viewModel.errorMessage
            == MockPhotoError.loadingFailed.localizedDescription
        )

        #expect(loader.loadCallCount == 1)
    }
    
    @Test("Existing image is preserved on failure")
    func preserveExistingImageOnFailure() async {

        let originalImage = makeImage()

        let loader = MockPhotoImageLoader(
            results: [
                .success(originalImage),
                .failure(MockPhotoError.loadingFailed)
            ]
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        // 첫 번째 사진 로딩 성공

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.originalImage === originalImage)

        // 두 번째 사진 로딩 실패

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.originalImage === originalImage)

        #expect(viewModel.displayImage === originalImage)

        #expect(viewModel.hasImage == true)

        #expect(viewModel.errorMessage != nil)

        #expect(viewModel.isLoading == false)

        #expect(loader.loadCallCount == 2)
    }
    
    @Test("Photo loading succeeds after retry")
    func retryPhotoLoading() async {

        let image = makeImage()

        let loader = MockPhotoImageLoader(
            results: [
                .failure(MockPhotoError.loadingFailed),
                .success(image)
            ]
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        let source = MockPhotoSource()

        // 첫 번째 요청

        await viewModel.loadPhoto(from: source)

        #expect(viewModel.errorMessage != nil)

        #expect(viewModel.hasImage == false)

        // 두 번째 요청

        await viewModel.loadPhoto(from: source)

        #expect(viewModel.originalImage === image)

        #expect(viewModel.hasImage == true)

        #expect(viewModel.errorMessage == nil)

        #expect(viewModel.isLoading == false)

        #expect(loader.loadCallCount == 2)
    }
    
    @Test("Error message can be cleared")
    func clearError() async {

        let loader = MockPhotoImageLoader(
            results: [
                .failure(MockPhotoError.loadingFailed)
            ]
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.errorMessage != nil)

        viewModel.clearError()

        #expect(viewModel.errorMessage == nil)
    }
    
    @Test("Photo loading can be cancelled")
    func cancelPhotoLoading() async {

        let image = makeImage()

        let loader = MockPhotoImageLoader(
            results: [.success(image)],
            delay: .seconds(60)
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        let (started, continuation) =
            AsyncStream<Void>.makeStream()

        loader.onLoadStarted = {

            continuation.yield(())

            continuation.finish()
        }

        let task = Task {

            await viewModel.loadPhoto(
                from: MockPhotoSource()
            )
        }

        // 실제 로더 호출이 시작될 때까지 대기

        var iterator = started.makeAsyncIterator()

        _ = await iterator.next()

        #expect(viewModel.isLoading == true)

        // 로딩 작업 취소

        task.cancel()

        await task.value

        #expect(viewModel.isLoading == false)

        #expect(viewModel.errorMessage == nil)

        #expect(viewModel.originalImage == nil)

        #expect(viewModel.hasImage == false)

        #expect(loader.loadCallCount == 1)
    }
    
    @Test(
        "Editor tool selection",
        arguments: PhotoEditorTool.allCases.filter {
            $0 != .crop
        }
    )
    func selectTool(tool: PhotoEditorTool) {

        let loader = MockPhotoImageLoader(
            results: []
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        viewModel.selectTool(tool)

        #expect(viewModel.selectedTool == tool)

        #expect(!viewModel.isCropping)
    }
    
    @Test("Crop tool cannot be selected without an image")
    func selectCropToolWithoutImage() {

        let loader = MockPhotoImageLoader(
            results: []
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        viewModel.selectTool(.crop)

        #expect(!viewModel.hasImage)

        #expect(viewModel.selectedTool == .adjust)

        #expect(!viewModel.isCropping)

        #expect(viewModel.cropSession == nil)
    }
    
    @Test(
        "Failed crop entry preserves previously selected tool",
        arguments: PhotoEditorTool.allCases.filter {
            $0 != .crop
        }
    )
    func failedCropEntryPreservesSelectedTool(
        tool: PhotoEditorTool
    ) {

        let loader = MockPhotoImageLoader(
            results: []
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        viewModel.selectTool(tool)

        viewModel.selectTool(.crop)

        #expect(viewModel.selectedTool == tool)

        #expect(!viewModel.isCropping)

        #expect(viewModel.cropSession == nil)
    }
    
    @Test("New photo resets adjustment")
    func newPhotoResetsAdjustment() async {

        let firstImage = makeImage(color: .red)

        let secondImage = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [
                .success(firstImage),
                .success(secondImage)
            ]
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        #expect(viewModel.hasAdjustments)

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.originalImage === secondImage)

        #expect(viewModel.adjustment.isIdentity)

        #expect(!viewModel.hasAdjustments)
    }
    
    @Test("Failed photo loading preserves adjustment")
    func failedLoadingPreservesAdjustment() async {

        let image = makeImage()

        let loader = MockPhotoImageLoader(
            results: [
                .success(image),
                .failure(MockPhotoError.loadingFailed)
            ]
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        let previousAdjustment = viewModel.adjustment

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.originalImage === image)

        #expect(viewModel.adjustment == previousAdjustment)

        #expect(viewModel.hasAdjustments)

        #expect(viewModel.errorMessage != nil)
    }
    
    @Test("Adjustment is ignored without an image")
    func adjustmentWithoutImage() {

        let loader = MockPhotoImageLoader(
            results: []
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        #expect(viewModel.adjustment.isIdentity)

        #expect(!viewModel.hasAdjustments)
    }
    
    @Test("Adjustment values are updated independently")
    func independentAdjustmentValues() async {

        let loader = MockPhotoImageLoader(
            results: [
                .success(makeImage())
            ]
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        viewModel.updateAdjustment(
            1.5,
            for: .contrast
        )

        viewModel.updateAdjustment(
            0.5,
            for: .saturation
        )

        #expect(
            viewModel.adjustment.brightness == 0.5
        )

        #expect(
            viewModel.adjustment.contrast == 1.5
        )

        #expect(
            viewModel.adjustment.saturation == 0.5
        )

        #expect(viewModel.hasAdjustments)
    }
    
    @Test("Single adjustment reset preserves other values")
    func resetSingleAdjustment() async {

        let loader = MockPhotoImageLoader(
            results: [
                .success(makeImage())
            ]
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        viewModel.updateAdjustment(
            1.5,
            for: .contrast
        )

        viewModel.resetAdjustment(.brightness)

        #expect(
            viewModel.adjustment.brightness == 0.0
        )

        #expect(
            viewModel.adjustment.contrast == 1.5
        )

        #expect(viewModel.hasAdjustments)
    }
    
    @Test("Reset all restores identity adjustment")
    func resetAllAdjustmentValues() async {

        let loader = MockPhotoImageLoader(
            results: [
                .success(makeImage())
            ]
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        viewModel.updateAdjustment(
            1.5,
            for: .contrast
        )

        viewModel.updateAdjustment(
            0.5,
            for: .saturation
        )

        viewModel.resetAllAdjustments()

        #expect(
            viewModel.adjustment == .identity
        )

        #expect(!viewModel.hasAdjustments)
    }
    
    @Test("Adjustment renders edited image")
    func rendersEditedImage() async {

        let original = makeImage(color: .red)

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        await viewModel.waitForRendering()

        #expect(viewModel.originalImage === original)

        #expect(viewModel.editedImage === edited)

        #expect(viewModel.displayImage === edited)

        #expect(!viewModel.isRendering)

        #expect(viewModel.renderingErrorMessage == nil)

        let callCount = await engine.renderCallCount

        #expect(callCount == 1)
    }
    
    @Test("Rendering always uses original image")
    func rendersFromOriginalImage() async {

        let original = makeImage(color: .red)

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.3,
            for: .brightness
        )

        await viewModel.waitForRendering()

        viewModel.updateAdjustment(
            1.5,
            for: .contrast
        )

        await viewModel.waitForRendering()

        let images = await engine.receivedImages

        #expect(images.count == 2)

        #expect(
            images.allSatisfy {
                $0 === original
            }
        )
    }
    
    @Test("Only latest pending adjustment is rendered")
    func rendersLatestAdjustment() async {

        let original = makeImage()

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage(color: .blue)
        )

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .milliseconds(80)
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.1,
            for: .brightness
        )

        viewModel.updateAdjustment(
            0.2,
            for: .brightness
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        await viewModel.waitForRendering()

        let adjustments =
            await engine.receivedAdjustments

        #expect(adjustments.count == 1)

        #expect(
            adjustments.last?.brightness == 0.5
        )

        #expect(
            viewModel.adjustment.brightness == 0.5
        )

        #expect(!viewModel.isRendering)
    }
    
    @Test("Reset all restores original image immediately")
    func resetRestoresOriginalImage() async {

        let original = makeImage(color: .red)

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        await viewModel.waitForRendering()

        #expect(viewModel.displayImage === edited)

        viewModel.resetAllAdjustments()

        #expect(viewModel.adjustment.isIdentity)

        #expect(viewModel.editedImage == nil)

        #expect(viewModel.displayImage === original)

        #expect(!viewModel.isRendering)

        let callCount = await engine.renderCallCount

        #expect(callCount == 1)
    }
    
    @Test("Cancelled rendering does not update image")
    func cancelsRendering() async {

        let original = makeImage()

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage(color: .blue)
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .seconds(1)
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        #expect(viewModel.isRendering)

        viewModel.cancelRendering()

        #expect(!viewModel.isRendering)

        #expect(viewModel.editedImage == nil)

        #expect(viewModel.displayImage === original)

        #expect(viewModel.renderingErrorMessage == nil)
    }
    
    @Test("Rendering failure preserves original image")
    func renderingFailure() async {

        let original = makeImage()

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage(),
            shouldFail: true
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        await viewModel.waitForRendering()

        #expect(viewModel.originalImage === original)

        #expect(viewModel.displayImage === original)

        #expect(viewModel.editedImage == nil)

        #expect(viewModel.renderingErrorMessage != nil)

        #expect(!viewModel.isRendering)
    }
    
    @Test("Filter cannot be selected without an image")
    func filterWithoutImage() async {

        let viewModel = PhotoEditorViewModel()

        viewModel.selectFilter(.sepia)

        #expect(viewModel.selectedFilter == .original)

        #expect(viewModel.editState.isIdentity)

        #expect(!viewModel.hasFilter)

        #expect(!viewModel.isRendering)
    }
    
    @Test("Selecting filter renders edited image")
    func rendersSelectedFilter() async {

        let original = makeImage(color: .red)

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectFilter(.sepia)

        await viewModel.waitForRendering()

        #expect(viewModel.selectedFilter == .sepia)

        #expect(viewModel.hasFilter)

        #expect(viewModel.hasEdits)

        #expect(viewModel.editedImage === edited)

        #expect(viewModel.originalImage === original)

        #expect(viewModel.lastRenderedState == viewModel.editState)

        #expect(viewModel.isPreviewUpToDate)

        #expect(viewModel.canExport)

        let states = await engine.receivedStates

        #expect(states.count == 1)

        #expect(states.last?.filter == .sepia)
    }
    
    @Test("Rendering receives combined edit state")
    func rendersCombinedEditState() async {

        let original = makeImage(color: .red)

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        viewModel.selectFilter(.sepia)

        await viewModel.waitForRendering()

        let states = await engine.receivedStates

        #expect(states.last?.adjustment.brightness == 0.5)

        #expect(states.last?.filter == .sepia)

        #expect(viewModel.adjustment.brightness == 0.5)

        #expect(viewModel.selectedFilter == .sepia)

        #expect(viewModel.isPreviewUpToDate)
    }
    
    @Test("Selecting same filter avoids redundant rendering")
    func avoidsDuplicateFilterRendering() async {

        let original = makeImage()

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectFilter(.mono)

        await viewModel.waitForRendering()

        viewModel.selectFilter(.mono)

        await viewModel.waitForRendering()

        let count = await engine.renderCallCount

        #expect(count == 1)
    }
    
    @Test("Rapid filter changes render latest state")
    func rendersLatestFilter() async {

        let original = makeImage()

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .milliseconds(80)
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectFilter(.mono)

        viewModel.selectFilter(.sepia)

        viewModel.selectFilter(.vivid)

        await viewModel.waitForRendering()

        let states = await engine.receivedStates

        #expect(states.count == 1)

        #expect(states.last?.filter == .vivid)

        #expect(viewModel.selectedFilter == .vivid)

        #expect(viewModel.lastRenderedState?.filter == .vivid)
    }
    
    @Test("Reset filter preserves adjustments")
    func resetFilterPreservesAdjustments() async {

        let original = makeImage()

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        viewModel.selectFilter(.sepia)

        await viewModel.waitForRendering()

        viewModel.resetFilter()

        await viewModel.waitForRendering()

        #expect(viewModel.selectedFilter == .original)

        #expect(viewModel.adjustment.brightness == 0.5)

        #expect(viewModel.hasAdjustments)

        #expect(!viewModel.hasFilter)

        #expect(viewModel.hasEdits)

        let states = await engine.receivedStates

        #expect(states.last?.filter == .original)

        #expect(states.last?.adjustment.brightness == 0.5)
    }
    
    @Test("Reset adjustments preserves selected filter")
    func resetAdjustmentsPreservesFilter() async {

        let original = makeImage()

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        viewModel.selectFilter(.noir)

        await viewModel.waitForRendering()

        viewModel.resetAllAdjustments()

        await viewModel.waitForRendering()

        #expect(viewModel.adjustment.isIdentity)

        #expect(viewModel.selectedFilter == .noir)

        #expect(!viewModel.hasAdjustments)

        #expect(viewModel.hasFilter)

        #expect(viewModel.hasEdits)

        let states = await engine.receivedStates

        #expect(states.last?.adjustment.isIdentity == true)

        #expect(states.last?.filter == .noir)
    }
    
    @Test("Reset all edits restores original image")
    func resetAllEditsRestoresOriginal() async {

        let original = makeImage()

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        viewModel.selectFilter(.warm)

        await viewModel.waitForRendering()

        let previousCount = await engine.renderCallCount

        viewModel.resetAllEdits()

        await viewModel.waitForRendering()

        #expect(viewModel.editState.isIdentity)

        #expect(viewModel.editedImage == nil)

        #expect(viewModel.displayImage === original)

        #expect(viewModel.lastRenderedState == .identity)

        #expect(viewModel.isPreviewUpToDate)

        #expect(viewModel.canExport)

        #expect(!viewModel.isRendering)

        let currentCount = await engine.renderCallCount

        #expect(previousCount == currentCount)
    }
    
    @Test("Loading new photo resets entire edit state")
    func newPhotoResetsEditState() async {

        let firstImage = makeImage(color: .red)

        let secondImage = makeImage(color: .green)

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [
                .success(firstImage),
                .success(secondImage)
            ]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        viewModel.selectFilter(.sepia)

        await viewModel.waitForRendering()

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.originalImage === secondImage)

        #expect(viewModel.displayImage === secondImage)

        #expect(viewModel.editedImage == nil)

        #expect(viewModel.editState.isIdentity)

        #expect(viewModel.lastRenderedState == .identity)

        #expect(viewModel.isPreviewUpToDate)
    }
    
    @Test("Failed photo replacement preserves edit state")
    func failedReplacementPreservesEditState() async {

        let original = makeImage()

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [
                .success(original),
                .failure(MockPhotoError.loadingFailed)
            ]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.5,
            for: .brightness
        )

        viewModel.selectFilter(.sepia)

        await viewModel.waitForRendering()

        let previousState = viewModel.editState

        let previousCount = await engine.renderCallCount

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.editState == previousState)

        #expect(viewModel.originalImage === original)

        #expect(viewModel.editedImage === edited)

        #expect(viewModel.errorMessage != nil)

        #expect(viewModel.isPreviewUpToDate)

        let currentCount = await engine.renderCallCount

        #expect(previousCount == currentCount)
    }
    
    @Test("Export is unavailable until rendering completes")
    func exportRequiresLatestRendering() async {

        let original = makeImage()

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.canExport)

        viewModel.selectFilter(.sepia)

        #expect(viewModel.isRendering)

        #expect(!viewModel.isPreviewUpToDate)

        #expect(!viewModel.canExport)

        await viewModel.waitForRendering()

        #expect(!viewModel.isRendering)

        #expect(viewModel.isPreviewUpToDate)

        #expect(viewModel.canExport)
    }
    
    @Test("Cancelled rendering cannot export stale preview")
    func cancelledRenderingPreventsExport() async {

        let original = makeImage()

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectFilter(.sepia)

        await viewModel.waitForRendering()

        #expect(viewModel.canExport)

        viewModel.selectFilter(.noir)

        viewModel.cancelRendering()

        #expect(viewModel.selectedFilter == .noir)

        #expect(viewModel.lastRenderedState?.filter == .sepia)

        #expect(viewModel.editedImage === edited)

        #expect(!viewModel.isRendering)

        #expect(!viewModel.isPreviewUpToDate)

        #expect(!viewModel.canExport)
    }
    
    @Test("Clearing rendering error does not validate stale preview")
    func clearingErrorPreventsInvalidExport() async {

        let original = makeImage()

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited,
            shouldFail: true
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectFilter(.sepia)

        await viewModel.waitForRendering()

        #expect(viewModel.renderingErrorMessage != nil)

        #expect(!viewModel.canExport)

        viewModel.clearRenderingError()

        #expect(viewModel.renderingErrorMessage == nil)

        #expect(!viewModel.isPreviewUpToDate)

        #expect(!viewModel.canExport)
    }
    
    private func makeMockThumbnails()
        -> [PhotoFilter: UIImage] {

        let image = makeImage()

        return Dictionary(
            uniqueKeysWithValues:
                PhotoFilter.allCases.map { filter in

                    (filter, image)
                }
        )
    }
    
    @Test("Entering filters generates thumbnails")
    func generatesFilterThumbnails() async {

        let original = makeImage()

        let thumbnails = makeMockThumbnails()

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoThumbnailEngine(
            result: thumbnails
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            thumbnailEngine: engine
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.filterThumbnails.isEmpty)

        viewModel.selectTool(.filters)

        await viewModel.waitForThumbnailGeneration()

        #expect(
            viewModel.filterThumbnails.count
                == PhotoFilter.allCases.count
        )

        #expect(!viewModel.isGeneratingThumbnails)

        #expect(viewModel.thumbnailErrorMessage == nil)

        let count = await engine.generationCallCount

        #expect(count == 1)
    }
    
    @Test("Filter thumbnails are reused from cache")
    func reusesThumbnailCache() async {

        let loader = MockPhotoImageLoader(
            results: [.success(makeImage())]
        )

        let engine = MockPhotoThumbnailEngine(
            result: makeMockThumbnails()
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            thumbnailEngine: engine
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectTool(.filters)

        await viewModel.waitForThumbnailGeneration()

        viewModel.selectTool(.adjust)

        viewModel.selectTool(.filters)

        await viewModel.waitForThumbnailGeneration()

        let count = await engine.generationCallCount

        #expect(count == 1)
    }
    
    @Test("Replacing photo invalidates thumbnail cache")
    func invalidatesCacheOnReplacement() async {

        let first = makeImage(color: .red)

        let second = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [
                .success(first),
                .success(second)
            ]
        )

        let engine = MockPhotoThumbnailEngine(
            result: makeMockThumbnails()
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            thumbnailEngine: engine
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectTool(.filters)

        await viewModel.waitForThumbnailGeneration()

        let previousPhotoID = viewModel.photoID

        viewModel.selectTool(.adjust)

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.photoID != previousPhotoID)

        #expect(viewModel.filterThumbnails.isEmpty)

        viewModel.selectTool(.filters)

        await viewModel.waitForThumbnailGeneration()

        let images = await engine.receivedImages

        #expect(images.count == 2)

        #expect(images.last === second)
    }
    
    @Test("Failed replacement preserves thumbnail cache")
    func preservesCacheOnFailure() async {

        let loader = MockPhotoImageLoader(
            results: [
                .success(makeImage()),
                .failure(MockPhotoError.loadingFailed)
            ]
        )

        let engine = MockPhotoThumbnailEngine(
            result: makeMockThumbnails()
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            thumbnailEngine: engine
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectTool(.filters)

        await viewModel.waitForThumbnailGeneration()

        let previousPhotoID = viewModel.photoID

        let previousThumbnail =
            viewModel.filterThumbnails[.original]

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.photoID == previousPhotoID)

        #expect(
            viewModel.filterThumbnails[.original]
                === previousThumbnail
        )

        let count = await engine.generationCallCount

        #expect(count == 1)
    }
    
    @Test("Duplicate thumbnail requests are ignored")
    func preventsDuplicateGeneration() async {

        let loader = MockPhotoImageLoader(
            results: [.success(makeImage())]
        )

        let engine = MockPhotoThumbnailEngine(
            result: makeMockThumbnails()
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            thumbnailEngine: engine
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.prepareFilterThumbnails()

        viewModel.prepareFilterThumbnails()

        viewModel.prepareFilterThumbnails()

        await viewModel.waitForThumbnailGeneration()

        let count = await engine.generationCallCount

        #expect(count == 1)
    }
    
    @Test("Thumbnail failure preserves original photo")
    func thumbnailGenerationFailure() async {

        let original = makeImage()

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoThumbnailEngine(
            result: [:],
            shouldFail: true
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            thumbnailEngine: engine
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectTool(.filters)

        await viewModel.waitForThumbnailGeneration()

        #expect(viewModel.originalImage === original)

        #expect(viewModel.filterThumbnails.isEmpty)

        #expect(viewModel.thumbnailErrorMessage != nil)

        #expect(!viewModel.isGeneratingThumbnails)

        #expect(viewModel.canExport)
    }
    
    @Test("Stale rendering result cannot overwrite latest image")
    func ignoresStaleRenderingResult() async {

        let original = makeImage(color: .red)

        let firstResult = makeImage(color: .green)

        let secondResult = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = ControlledPhotoEditingEngine()

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        // 첫 번째 렌더링 요청

        viewModel.selectFilter(.sepia)

        let firstTask = viewModel.currentRenderingTask

        await engine.waitForRequest(0)

        // 두 번째 렌더링 요청

        viewModel.selectFilter(.noir)

        let secondTask = viewModel.currentRenderingTask

        await engine.waitForRequest(1)

        // 두 번째 작업을 먼저 완료

        await engine.completeRequest(
            1,
            with: secondResult
        )

        await secondTask?.value

        #expect(viewModel.editedImage === secondResult)

        #expect(viewModel.selectedFilter == .noir)

        #expect(viewModel.canExport)

        // 취소된 첫 번째 작업을 나중에 완료

        await engine.completeRequest(
            0,
            with: firstResult
        )

        await firstTask?.value

        // 이전 결과가 최신 결과를 덮어쓰지 않아야 함

        #expect(viewModel.editedImage === secondResult)

        #expect(viewModel.displayImage === secondResult)

        #expect(viewModel.lastRenderedState?.filter == .noir)

        #expect(viewModel.isPreviewUpToDate)

        #expect(!viewModel.isRendering)

        #expect(viewModel.renderingErrorMessage == nil)
    }
    
    @Test("Pending rendering resumes when editor reappears")
    func resumesRenderingOnAppear() async {

        let original = makeImage(color: .red)

        let result = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: result
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectFilter(.sepia)

        viewModel.onDisappear()

        #expect(!viewModel.isRendering)

        #expect(!viewModel.isPreviewUpToDate)

        #expect(!viewModel.canExport)

        viewModel.onAppear()

        await viewModel.waitForRendering()

        #expect(viewModel.editedImage === result)

        #expect(viewModel.isPreviewUpToDate)

        #expect(viewModel.canExport)
    }
    
    @Test("Up-to-date preview is not rendered again")
    func avoidsUnnecessaryRenderingOnAppear() async {

        let loader = MockPhotoImageLoader(
            results: [.success(makeImage())]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage(color: .blue)
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectFilter(.sepia)

        await viewModel.waitForRendering()

        viewModel.onDisappear()

        viewModel.onAppear()

        await viewModel.waitForRendering()

        let count = await engine.renderCallCount

        #expect(count == 1)

        #expect(viewModel.isPreviewUpToDate)
    }
    
    @Test("Pending thumbnails resume when editor reappears")
    func resumesThumbnailGenerationOnAppear() async {

        let loader = MockPhotoImageLoader(
            results: [.success(makeImage())]
        )

        let engine = MockPhotoThumbnailEngine(
            result: makeMockThumbnails()
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            thumbnailEngine: engine
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectTool(.filters)

        viewModel.onDisappear()

        #expect(!viewModel.isGeneratingThumbnails)

        #expect(viewModel.filterThumbnails.isEmpty)

        viewModel.onAppear()

        await viewModel.waitForThumbnailGeneration()

        #expect(
            viewModel.filterThumbnails.count
                == PhotoFilter.allCases.count
        )

        #expect(!viewModel.isGeneratingThumbnails)

        #expect(viewModel.thumbnailErrorMessage == nil)
    }
    
    @Test("Thumbnail cache survives editor disappearance")
    func preservesThumbnailCacheOnDisappear() async {

        let loader = MockPhotoImageLoader(
            results: [.success(makeImage())]
        )

        let engine = MockPhotoThumbnailEngine(
            result: makeMockThumbnails()
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            thumbnailEngine: engine
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectTool(.filters)

        await viewModel.waitForThumbnailGeneration()

        viewModel.onDisappear()

        viewModel.onAppear()

        await viewModel.waitForThumbnailGeneration()

        let count = await engine.generationCallCount

        #expect(count == 1)

        #expect(
            viewModel.filterThumbnails.count
                == PhotoFilter.allCases.count
        )
    }
    
    @Test("Cancelled photo replacement restores pending editing")
    func restoresEditingAfterCancelledReplacement() async {

        let original = makeImage(color: .red)

        let replacement = makeImage(color: .green)

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [
                .success(original),
                .success(replacement)
            ]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .milliseconds(80)
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectFilter(.sepia)

        let previousPhotoID = viewModel.photoID

        loader.delay = .seconds(10)

        let (stream, continuation) =
            AsyncStream<Void>.makeStream()

        loader.onLoadStarted = {

            continuation.yield(())

            continuation.finish()
        }

        let replacementTask = Task {

            await viewModel.loadPhoto(
                from: MockPhotoSource()
            )
        }

        var iterator = stream.makeAsyncIterator()

        _ = await iterator.next()

        replacementTask.cancel()

        await replacementTask.value

        await viewModel.waitForRendering()

        #expect(viewModel.originalImage === original)

        #expect(viewModel.photoID == previousPhotoID)

        #expect(viewModel.selectedFilter == .sepia)

        #expect(viewModel.editedImage === edited)

        #expect(viewModel.isPreviewUpToDate)

        #expect(!viewModel.isLoading)

        #expect(viewModel.errorMessage == nil)

        #expect(viewModel.canExport)
    }
    
    @Test("Main rendering completes while thumbnails are pending")
    func rendersIndependentlyOfThumbnails() async {

        let original = makeImage(color: .red)

        let edited = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let editingEngine = MockPhotoEditingEngine(
            resultImage: edited
        )

        let thumbnailEngine =
            ControlledPhotoThumbnailEngine()

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: editingEngine,
            renderingDebounce: .zero,
            thumbnailEngine: thumbnailEngine
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectTool(.filters)

        await thumbnailEngine.waitForRequest(0)

        #expect(viewModel.isGeneratingThumbnails)

        // 썸네일 생성이 끝나지 않은 상태에서 필터 선택

        viewModel.selectFilter(.sepia)

        await viewModel.waitForRendering()

        #expect(viewModel.editedImage === edited)

        #expect(!viewModel.isRendering)

        #expect(viewModel.isGeneratingThumbnails)

        #expect(viewModel.canExport)

        // 썸네일 생성 완료

        await thumbnailEngine.completeRequest(
            0,
            with: makeMockThumbnails()
        )

        await viewModel.waitForThumbnailGeneration()

        #expect(!viewModel.isGeneratingThumbnails)

        #expect(
            viewModel.filterThumbnails.count
                == PhotoFilter.allCases.count
        )

        #expect(viewModel.editedImage === edited)
    }
    
    @Test("Stale thumbnails cannot overwrite replacement photo cache")
    func ignoresStaleThumbnailResults() async {

        let first = makeImage(color: .red)

        let second = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [
                .success(first),
                .success(second)
            ]
        )

        let engine = ControlledPhotoThumbnailEngine()

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            thumbnailEngine: engine
        )

        let firstThumbnails = Dictionary(
            uniqueKeysWithValues:
                PhotoFilter.allCases.map {
                    ($0, first)
                }
        )

        let secondThumbnails = Dictionary(
            uniqueKeysWithValues:
                PhotoFilter.allCases.map {
                    ($0, second)
                }
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectTool(.filters)

        let firstTask = viewModel.currentThumbnailTask

        await engine.waitForRequest(0)

        let firstPhotoID = viewModel.photoID

        // 썸네일 생성 중 사진 교체

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        let secondTask = viewModel.currentThumbnailTask

        await engine.waitForRequest(1)

        #expect(viewModel.photoID != firstPhotoID)

        // 새로운 사진의 썸네일 먼저 완료

        await engine.completeRequest(
            1,
            with: secondThumbnails
        )

        await secondTask?.value

        #expect(
            viewModel.filterThumbnails[.original] === second
        )

        // 이전 사진의 썸네일이 늦게 반환됨

        await engine.completeRequest(
            0,
            with: firstThumbnails
        )

        await firstTask?.value

        #expect(viewModel.originalImage === second)

        for filter in PhotoFilter.allCases {

            #expect(
                viewModel.filterThumbnails[filter] === second
            )
        }

        #expect(!viewModel.isGeneratingThumbnails)

        #expect(viewModel.thumbnailErrorMessage == nil)
    }
    
    @Test("Thumbnail generation can recover after failure")
    func retriesThumbnailGeneration() async {

        let original = makeImage()

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = ControlledPhotoThumbnailEngine()

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            thumbnailEngine: engine
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.selectTool(.filters)

        await engine.waitForRequest(0)

        // 첫 번째 요청 실패

        await engine.failRequest(0)

        await viewModel.waitForThumbnailGeneration()

        #expect(viewModel.thumbnailErrorMessage != nil)

        #expect(viewModel.filterThumbnails.isEmpty)

        #expect(!viewModel.isGeneratingThumbnails)

        #expect(viewModel.canExport)

        // Retry

        viewModel.retryThumbnailGeneration()

        await engine.waitForRequest(1)

        #expect(viewModel.thumbnailErrorMessage == nil)

        await engine.completeRequest(
            1,
            with: makeMockThumbnails()
        )

        await viewModel.waitForThumbnailGeneration()

        #expect(
            viewModel.filterThumbnails.count
                == PhotoFilter.allCases.count
        )

        #expect(viewModel.thumbnailErrorMessage == nil)

        #expect(!viewModel.isGeneratingThumbnails)

        let count = await engine.generationCallCount

        #expect(count == 2)
    }
    
    @Test("Rotation without image does not change state")
    func rotationWithoutImage() async {

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage()
        )

        let viewModel = PhotoEditorViewModel(
            editingEngine: engine,
            renderingDebounce: .zero
        )

        viewModel.rotateClockwise()
        viewModel.rotateCounterClockwise()
        viewModel.updateStraightenAngle(30)
        viewModel.toggleHorizontalFlip()
        viewModel.toggleVerticalFlip()

        #expect(viewModel.transform.isIdentity)
        #expect(!viewModel.hasRotationEdits)
        #expect(!viewModel.isRendering)

        let callCount = await engine.renderCallCount

        #expect(callCount == 0)
    }
    
    @Test("Clockwise rotation requests rendering")
    func clockwiseRotation() async {

        let original = makeImage(color: .red)
        let rendered = makeImage(color: .blue)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: rendered
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.rotateClockwise()

        await viewModel.waitForRendering()

        #expect(viewModel.rotation == .ninety)
        #expect(viewModel.hasRotationEdits)
        #expect(viewModel.originalImage === original)
        #expect(viewModel.editedImage === rendered)
        #expect(viewModel.isPreviewUpToDate)

        let states = await engine.receivedStates

        #expect(states.count == 1)

        #expect(
            states.last?.transform.rotation == .ninety
        )
    }
    
    @Test("Counterclockwise rotation updates state")
    func counterclockwiseRotation() async {

        let original = makeImage()

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage(color: .blue)
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.rotateCounterClockwise()

        await viewModel.waitForRendering()

        #expect(
            viewModel.rotation == .twoSeventy
        )

        let states = await engine.receivedStates

        #expect(
            states.last?.transform.rotation == .twoSeventy
        )
    }
    
    @Test("Four clockwise rotations restore original image")
    func fullRotationRestoresOriginal() async {

        let original = makeImage(color: .red)

        let loader = MockPhotoImageLoader(
            results: [.success(original)]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage(color: .blue)
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        for _ in 0..<4 {

            viewModel.rotateClockwise()

            await viewModel.waitForRendering()
        }

        #expect(viewModel.rotation == .zero)
        #expect(viewModel.transform.isIdentity)
        #expect(viewModel.editState.isIdentity)

        #expect(viewModel.editedImage == nil)
        #expect(viewModel.displayImage === original)
        #expect(viewModel.isPreviewUpToDate)

        let callCount = await engine.renderCallCount

        #expect(callCount == 3)
    }
    
    @Test("Rapid straighten changes render latest angle")
    func rendersLatestStraightenAngle() async {

        let loader = MockPhotoImageLoader(
            results: [.success(makeImage())]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage(color: .blue)
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .milliseconds(80)
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateStraightenAngle(5)
        viewModel.updateStraightenAngle(10)
        viewModel.updateStraightenAngle(15)
        viewModel.updateStraightenAngle(20)

        await viewModel.waitForRendering()

        #expect(viewModel.straightenAngle == 20)

        let states = await engine.receivedStates

        #expect(states.count == 1)

        #expect(
            states.last?.transform.straightenAngle == 20
        )
    }
    
    @Test("Duplicate straighten angle does not render again")
    func avoidsDuplicateStraightenRendering() async {

        let loader = MockPhotoImageLoader(
            results: [.success(makeImage())]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage(color: .blue)
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateStraightenAngle(15)

        await viewModel.waitForRendering()

        viewModel.updateStraightenAngle(15)

        await viewModel.waitForRendering()

        let callCount = await engine.renderCallCount

        #expect(callCount == 1)
    }
    
    @Test("Horizontal and vertical flips update state")
    func flipStateManagement() async {

        let loader = MockPhotoImageLoader(
            results: [.success(makeImage())]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage(color: .blue)
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.toggleHorizontalFlip()

        await viewModel.waitForRendering()

        #expect(viewModel.isFlippedHorizontally)
        #expect(!viewModel.isFlippedVertically)

        viewModel.toggleVerticalFlip()

        await viewModel.waitForRendering()

        #expect(viewModel.isFlippedHorizontally)
        #expect(viewModel.isFlippedVertically)

        let states = await engine.receivedStates

        #expect(
            states.last?.transform.isFlippedHorizontally == true
        )

        #expect(
            states.last?.transform.isFlippedVertically == true
        )

        viewModel.toggleHorizontalFlip()
        viewModel.toggleVerticalFlip()

        await viewModel.waitForRendering()

        #expect(viewModel.transform.isIdentity)
        #expect(viewModel.editedImage == nil)
    }
    
    @Test("Reset straighten preserves rotation and flip")
    func resetStraightenPreservesTransform() async {

        let loader = MockPhotoImageLoader(
            results: [.success(makeImage())]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage(color: .blue)
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.rotateClockwise()
        viewModel.toggleHorizontalFlip()
        viewModel.updateStraightenAngle(20)

        await viewModel.waitForRendering()

        viewModel.resetStraighten()

        await viewModel.waitForRendering()

        #expect(viewModel.straightenAngle == 0)
        #expect(viewModel.rotation == .ninety)
        #expect(viewModel.isFlippedHorizontally)
        #expect(viewModel.hasRotationEdits)
    }
    
    @Test("Reset rotation preserves adjustment and filter")
    func resetRotationPreservesOtherEdits() async {

        let loader = MockPhotoImageLoader(
            results: [.success(makeImage())]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage(color: .blue)
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.updateAdjustment(
            0.3,
            for: .brightness
        )

        viewModel.selectFilter(.sepia)

        viewModel.rotateClockwise()
        viewModel.updateStraightenAngle(15)
        viewModel.toggleHorizontalFlip()
        viewModel.toggleVerticalFlip()

        await viewModel.waitForRendering()

        viewModel.resetRotationAndFlip()

        await viewModel.waitForRendering()

        #expect(viewModel.transform.isIdentity)

        #expect(
            viewModel.adjustment.brightness == 0.3
        )

        #expect(viewModel.selectedFilter == .sepia)

        #expect(!viewModel.hasRotationEdits)
        #expect(viewModel.hasEdits)

        let states = await engine.receivedStates

        #expect(
            states.last?.transform.isIdentity == true
        )

        #expect(
            states.last?.filter == .sepia
        )
    }
    
    @Test("New photo resets rotation and reflection")
    func newPhotoResetsTransform() async {

        let firstImage = makeImage(color: .red)
        let secondImage = makeImage(color: .green)

        let loader = MockPhotoImageLoader(
            results: [
                .success(firstImage),
                .success(secondImage)
            ]
        )

        let engine = MockPhotoEditingEngine(
            resultImage: makeImage(color: .blue)
        )

        let viewModel = PhotoEditorViewModel(
            imageLoader: loader,
            editingEngine: engine,
            renderingDebounce: .zero
        )

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        viewModel.rotateClockwise()
        viewModel.updateStraightenAngle(25)
        viewModel.toggleHorizontalFlip()

        await viewModel.waitForRendering()

        await viewModel.loadPhoto(
            from: MockPhotoSource()
        )

        #expect(viewModel.originalImage === secondImage)
        #expect(viewModel.editedImage == nil)
        #expect(viewModel.transform.isIdentity)
        #expect(!viewModel.hasRotationEdits)
        #expect(viewModel.displayImage === secondImage)
    }
    
}
