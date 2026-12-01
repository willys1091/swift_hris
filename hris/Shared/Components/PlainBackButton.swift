import SwiftUI

private struct PlainBackButton: ViewModifier {
    @Environment(\.dismiss) private var dismiss

    var isBlocked = false
    var onBlocked: (() -> Void)?

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        if isBlocked, let onBlocked {
                            onBlocked()
                        } else {
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "chevron.backward")
                            .fontWeight(.semibold)
                            .foregroundStyle(AppColors.textTitle)
                    }
                    .accessibilityLabel(L10n.Core.a11yBack)
                }
                .hidingSharedBackground()
            }
            .background(PopGestureEnabler(isBlocked: isBlocked))
            .toolbar(.hidden, for: .tabBar)
    }
}

private struct PopGestureEnabler: UIViewControllerRepresentable {
    var isBlocked = false

    func makeUIViewController(context: Context) -> Enabler {
        let controller = Enabler()
        controller.isBlocked = isBlocked
        return controller
    }

    func updateUIViewController(_ controller: Enabler, context: Context) {
        controller.isBlocked = isBlocked
    }

    final class Enabler: UIViewController, UIGestureRecognizerDelegate {
        var isBlocked = false {
            didSet {
                guard isBlocked != oldValue else { return }
                applyContentGesture()
            }
        }

        private var disabledContentGesture = false

        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            navigationController?.interactivePopGestureRecognizer?.delegate = self
            applyContentGesture()
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            restoreContentGesture()
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            !isBlocked && (navigationController?.viewControllers.count ?? 0) > 1
        }

        private func applyContentGesture() {
            guard isBlocked else {
                restoreContentGesture()
                return
            }
            guard #available(iOS 26.0, *),
                  let gesture = navigationController?.interactiveContentPopGestureRecognizer,
                  gesture.isEnabled
            else { return }
            gesture.isEnabled = false
            disabledContentGesture = true
        }

        private func restoreContentGesture() {
            guard disabledContentGesture else { return }
            disabledContentGesture = false
            if #available(iOS 26.0, *) {
                navigationController?.interactiveContentPopGestureRecognizer?.isEnabled = true
            }
        }
    }
}

extension View {
    func plainBackButton() -> some View {
        modifier(PlainBackButton())
    }

    func plainBackButton(isBlocked: Bool, onBlocked: @escaping () -> Void) -> some View {
        modifier(PlainBackButton(isBlocked: isBlocked, onBlocked: onBlocked))
    }
}
