import AVKit
import Combine
import SwiftUI
import UIKit

@MainActor
final class PipGuideController: NSObject, ObservableObject {
    enum Status: String {
        case idle
        case preparing
        case active
        case failed
        case unsupported
    }

    let hostView = PipSourceView()

    @Published var status: Status = .idle
    @Published var lastError: String?
    @Published var isPictureInPictureActive = false
    @Published var currentStep: GuideStep = .keyboards {
        didSet { pipContentViewController?.update(step: currentStep) }
    }
    @Published var requestMockWalkthrough = false
    @Published var pipSupported = AVPictureInPictureController.isPictureInPictureSupported()
    @Published var injectionNote: String?

    private var pipController: AVPictureInPictureController?
    private var pipContentViewController: GuidePipViewController?
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid
    private var pendingOpenSettings = false

    var isSupported: Bool { pipSupported }

    func prepareIfNeeded() {
        configureAudioSession()
        pipSupported = AVPictureInPictureController.isPictureInPictureSupported()
        guard pipController == nil else { return }

        let content = GuidePipViewController()
        content.update(step: currentStep)
        pipContentViewController = content

        let source = AVPictureInPictureController.ContentSource(
            activeVideoCallSourceView: hostView,
            contentViewController: content
        )
        let controller = AVPictureInPictureController(contentSource: source)
        controller.delegate = self
        if #available(iOS 14.2, *) {
            controller.canStartPictureInPictureAutomaticallyFromInline = true
        }
        pipController = controller
    }

    func startFloatingGuide(openSettings: Bool) {
        lastError = nil
        injectionNote = nil
        pendingOpenSettings = openSettings
        prepareIfNeeded()

        guard isSupported else {
            status = .unsupported
            lastError = "Picture in Picture is unavailable in this environment (common in Simulator). Showing the in-app overlay instead."
            requestMockWalkthrough = true
            pendingOpenSettings = false
            return
        }

        guard let pipController else {
            status = .failed
            lastError = "Could not create the PiP controller."
            return
        }

        pipContentViewController?.update(step: currentStep)
        status = .preparing
        beginBackgroundTask()

        if pipController.isPictureInPictureActive {
            status = .active
            injectionNote = "Video-call PiP already active"
            if pendingOpenSettings {
                openKeyboardSettings()
            }
            endBackgroundTask()
            return
        }

        pipController.startPictureInPicture()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            guard let self, let pipController = self.pipController else { return }
            if !pipController.isPictureInPictureActive, self.status != .active {
                pipController.startPictureInPicture()
            }
        }
    }

    func stop() {
        pendingOpenSettings = false
        pipController?.stopPictureInPicture()
        isPictureInPictureActive = false
        if status != .unsupported {
            status = .idle
        }
        endBackgroundTask()
    }

    private func openKeyboardSettings() {
        pendingOpenSettings = false
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .moviePlayback,
                options: [.mixWithOthers]
            )
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            lastError = error.localizedDescription
        }
    }

    private func beginBackgroundTask() {
        endBackgroundTask()
        backgroundTask = UIApplication.shared.beginBackgroundTask(withName: "pip-guide") { [weak self] in
            Task { @MainActor in
                self?.endBackgroundTask()
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            self?.endBackgroundTask()
        }
    }

    private func endBackgroundTask() {
        if backgroundTask != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTask)
            backgroundTask = .invalid
        }
    }
}

extension PipGuideController: @preconcurrency AVPictureInPictureControllerDelegate {
    func pictureInPictureControllerWillStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        isPictureInPictureActive = true
        pipContentViewController?.update(step: currentStep)
    }

    func pictureInPictureControllerDidStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        isPictureInPictureActive = true
        status = .active
        injectionNote = "Video-call PiP content controller is on screen"
        pipContentViewController?.update(step: currentStep)
        if pendingOpenSettings {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                self?.openKeyboardSettings()
            }
        }
        endBackgroundTask()
    }

    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, failedToStartPictureInPictureWithError error: Error) {
        status = .failed
        lastError = error.localizedDescription
        isPictureInPictureActive = false
        pendingOpenSettings = false
        endBackgroundTask()
    }

    func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        isPictureInPictureActive = false
        pendingOpenSettings = false
        if status == .active {
            status = .idle
        }
        endBackgroundTask()
    }

    func pictureInPictureController(
        _ pictureInPictureController: AVPictureInPictureController,
        restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void
    ) {
        completionHandler(true)
    }
}
