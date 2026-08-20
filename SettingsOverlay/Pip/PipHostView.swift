import SwiftUI
import UIKit

/// In-app source view for video-call PiP. Its size sets the floating window aspect ratio.
final class PipSourceView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(red: 0.17, green: 0.17, blue: 0.18, alpha: 1)
        isUserInteractionEnabled = false
        isAccessibilityElement = false
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

struct PipHostRepresentable: UIViewRepresentable {
    let hostView: PipSourceView

    func makeUIView(context: Context) -> PipSourceView {
        hostView
    }

    func updateUIView(_ uiView: PipSourceView, context: Context) {}
}
