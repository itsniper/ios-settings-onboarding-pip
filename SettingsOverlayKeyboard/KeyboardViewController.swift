import UIKit

final class KeyboardViewController: UIInputViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(white: 0.89, alpha: 1)

        let title = UILabel()
        title.text = "Flow Guide Keyboard"
        title.font = .systemFont(ofSize: 16, weight: .semibold)
        title.textAlignment = .center
        title.translatesAutoresizingMaskIntoConstraints = false

        let subtitle = UILabel()
        subtitle.text = hasFullAccess
            ? "Full Access is on — demo keyboard ready."
            : "Turn on Allow Full Access in Settings to finish setup."
        subtitle.font = .systemFont(ofSize: 13)
        subtitle.textColor = .secondaryLabel
        subtitle.textAlignment = .center
        subtitle.numberOfLines = 0
        subtitle.translatesAutoresizingMaskIntoConstraints = false

        let next = UIButton(type: .system)
        next.setTitle("Next keyboard", for: .normal)
        next.addTarget(self, action: #selector(advance), for: .touchUpInside)
        next.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(title)
        view.addSubview(subtitle)
        view.addSubview(next)

        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 18),
            subtitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            subtitle.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            subtitle.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 8),
            next.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            next.topAnchor.constraint(equalTo: subtitle.bottomAnchor, constant: 16),
            view.heightAnchor.constraint(greaterThanOrEqualToConstant: 160)
        ])
    }

    @objc private func advance() {
        advanceToNextInputMode()
    }
}
