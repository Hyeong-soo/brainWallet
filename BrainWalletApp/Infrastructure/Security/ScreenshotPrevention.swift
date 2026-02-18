import SwiftUI
import UIKit

struct SecureView<Content: View>: UIViewControllerRepresentable {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    func makeUIViewController(context: Context) -> SecureHostingController<Content> {
        SecureHostingController(content: content)
    }

    func updateUIViewController(_ controller: SecureHostingController<Content>, context: Context) {
        controller.hostingController.rootView = content
    }
}

final class SecureHostingController<Content: View>: UIViewController {
    let hostingController: UIHostingController<Content>

    init(content: Content) {
        hostingController = UIHostingController(rootView: content)
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        let field = PassthroughSecureField()
        field.isSecureTextEntry = true
        field.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(field)
        NSLayoutConstraint.activate([
            field.topAnchor.constraint(equalTo: view.topAnchor),
            field.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            field.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            field.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        addChild(hostingController)
        hostingController.view.backgroundColor = .clear
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false

        // Add content inside the secure field's canary view for screenshot prevention.
        // The canary view is hidden by iOS during screenshots/screen recording.
        let parentForContent: UIView = field.subviews.first ?? view
        parentForContent.addSubview(hostingController.view)

        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        hostingController.didMove(toParent: self)
    }
}

/// A UITextField subclass that never becomes first responder,
/// preventing keyboard popups while keeping user interaction enabled
/// so touch events pass through to child views.
private final class PassthroughSecureField: UITextField {
    override var canBecomeFirstResponder: Bool { false }
}
