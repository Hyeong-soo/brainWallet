import SwiftUI
import UIKit

struct SecureView<Content: View>: UIViewRepresentable {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    func makeUIView(context: Context) -> SecureContainerView<Content> {
        SecureContainerView(content: content)
    }

    func updateUIView(_ uiView: SecureContainerView<Content>, context: Context) {}
}

final class SecureContainerView<Content: View>: UIView {
    private let hostingController: UIHostingController<Content>
    private let secureField = UITextField()

    init(content: Content) {
        hostingController = UIHostingController(rootView: content)
        super.init(frame: .zero)
        setupSecureField()
        setupHostingController()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupSecureField() {
        secureField.isSecureTextEntry = true
        secureField.isUserInteractionEnabled = false
        addSubview(secureField)
        secureField.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            secureField.topAnchor.constraint(equalTo: topAnchor),
            secureField.leadingAnchor.constraint(equalTo: leadingAnchor),
            secureField.trailingAnchor.constraint(equalTo: trailingAnchor),
            secureField.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])

        // Move the hosting controller's view into the secure field's layer
        guard let secureLayer = secureField.layer.sublayers?.first else { return }
        secureLayer.addSublayer(hostingController.view.layer)
    }

    private func setupHostingController() {
        hostingController.view.backgroundColor = .clear
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        addSubview(hostingController.view)
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: topAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: trailingAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        hostingController.view.frame = bounds
    }
}
