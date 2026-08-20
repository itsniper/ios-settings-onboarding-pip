import AVKit
import SwiftUI
import UIKit

/// Official custom-PiP surface. On modern iOS the floating window is composited
/// out of process, so UIKit injected into `PGHostedWindow` never shows. This
/// controller is what the system records: SwiftUI plus a sample-buffer copy of
/// the same card so the remote compositor has pixels either way.
final class GuidePipViewController: AVPictureInPictureVideoCallViewController {
    private let sampleView = SampleBufferView()
    private var hosting: UIHostingController<GuideCardView>?
    private var keepAlive: Timer?
    private var lastStep: GuideStep = .keyboards

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.17, green: 0.17, blue: 0.18, alpha: 1)
        preferredContentSize = CardSampleBuffer.logicalSize

        sampleView.translatesAutoresizingMaskIntoConstraints = false
        sampleView.configure()
        view.addSubview(sampleView)
        NSLayoutConstraint.activate([
            sampleView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            sampleView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sampleView.topAnchor.constraint(equalTo: view.topAnchor),
            sampleView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        let host = UIHostingController(rootView: GuideCardView(currentStep: lastStep, compact: true))
        host.view.backgroundColor = .clear
        host.view.translatesAutoresizingMaskIntoConstraints = false
        addChild(host)
        view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        host.didMove(toParent: self)
        hosting = host

        update(step: lastStep)
    }

    func update(step: GuideStep) {
        lastStep = step
        preferredContentSize = CardSampleBuffer.logicalSize
        hosting?.rootView = GuideCardView(currentStep: step, compact: true)
        enqueueFrame()
        startKeepAlive()
    }

    func startKeepAlive() {
        keepAlive?.invalidate()
        keepAlive = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.enqueueFrame()
            }
        }
        if let keepAlive {
            RunLoop.main.add(keepAlive, forMode: .common)
        }
    }

    func stopKeepAlive() {
        keepAlive?.invalidate()
        keepAlive = nil
    }

    private func enqueueFrame() {
        if let buffer = CardSampleBuffer.make(step: lastStep) {
            sampleView.enqueue(buffer)
        }
    }
}
