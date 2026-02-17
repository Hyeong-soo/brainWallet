import SwiftUI

struct BackgroundBlurModifier: ViewModifier {
    @Environment(\.scenePhase) private var scenePhase
    @State private var showBlur = false

    func body(content: Content) -> some View {
        content
            .overlay {
                if showBlur {
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .ignoresSafeArea()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: showBlur)
            .onChange(of: scenePhase) { _, newPhase in
                showBlur = newPhase != .active
            }
    }
}

extension View {
    func blurOnBackground() -> some View {
        modifier(BackgroundBlurModifier())
    }
}
