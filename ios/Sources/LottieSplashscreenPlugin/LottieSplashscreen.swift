import Foundation
import UIKit
import Lottie

struct LottieShowConfig {
    let animationName: String
    let loop: Bool
    let speed: CGFloat
    let backgroundColor: UIColor
    let autoHideMs: Int?
}

enum LottieSplashscreenError: Error {
    case animationNotFound(String)
}

final class LottieSplashscreen {
    var defaultAnimationName = "splash"

    private weak var hostView: UIView?
    private var overlayView: UIView?
    private var animationView: LottieAnimationView?
    private var autoHideTask: DispatchWorkItem?
    private var preloadedAnimations: [String: LottieAnimation] = [:]

    func preload(animationName: String) throws {
        _ = try loadAnimation(named: animationName)
    }

    func setAnimation(name: String) {
        let normalized = normalizeAnimationName(name)
        defaultAnimationName = normalized
        if let animationView {
            animationView.animation = try? loadAnimation(named: normalized)
        }
    }

    func show(in hostView: UIView, config: LottieShowConfig) throws {
        self.hostView = hostView
        cancelAutoHide()

        let animation = try loadAnimation(named: config.animationName)
        let overlay = ensureOverlay(on: hostView)
        overlay.backgroundColor = config.backgroundColor
        overlay.alpha = 1

        let animationView = ensureAnimationView(on: overlay)
        animationView.animation = animation
        animationView.loopMode = config.loop ? .loop : .playOnce
        animationView.animationSpeed = config.speed
        animationView.play()

        if let autoHideMs = config.autoHideMs, autoHideMs > 0 {
            let workItem = DispatchWorkItem { [weak self] in
                self?.hide(fadeOutMs: 180)
            }
            autoHideTask = workItem
            DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(autoHideMs), execute: workItem)
        }
    }

    func hide(fadeOutMs: Int) {
        cancelAutoHide()

        guard let overlay = overlayView else {
            return
        }

        let teardown: () -> Void = { [weak self] in
            self?.animationView?.stop()
            self?.overlayView?.removeFromSuperview()
            self?.overlayView = nil
            self?.animationView = nil
        }

        if fadeOutMs > 0 {
            UIView.animate(withDuration: TimeInterval(fadeOutMs) / 1000.0, animations: {
                overlay.alpha = 0
            }, completion: { _ in
                teardown()
            })
        } else {
            teardown()
        }
    }

    private func ensureOverlay(on hostView: UIView) -> UIView {
        if let overlayView {
            if overlayView.superview == nil {
                hostView.addSubview(overlayView)
            }
            return overlayView
        }

        let overlay = UIView(frame: hostView.bounds)
        overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        overlay.isUserInteractionEnabled = true
        hostView.addSubview(overlay)
        overlayView = overlay
        return overlay
    }

    private func ensureAnimationView(on overlay: UIView) -> LottieAnimationView {
        if let animationView {
            return animationView
        }

        let animationView = LottieAnimationView()
        animationView.translatesAutoresizingMaskIntoConstraints = false
        animationView.contentMode = .scaleAspectFit

        overlay.addSubview(animationView)
        NSLayoutConstraint.activate([
            animationView.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            animationView.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            animationView.widthAnchor.constraint(lessThanOrEqualTo: overlay.widthAnchor, multiplier: 0.9),
            animationView.heightAnchor.constraint(lessThanOrEqualTo: overlay.heightAnchor, multiplier: 0.9)
        ])

        self.animationView = animationView
        return animationView
    }

    private func loadAnimation(named animationName: String) throws -> LottieAnimation {
        let normalized = normalizeAnimationName(animationName)
        if let cached = preloadedAnimations[normalized] {
            return cached
        }

        if let animation = LottieAnimation.named(normalized, bundle: .main) {
            preloadedAnimations[normalized] = animation
            return animation
        }

        if let animation = loadAnimationFromBundlePath(normalized) {
            preloadedAnimations[normalized] = animation
            return animation
        }

        if !normalized.hasPrefix("public/"),
           let animation = loadAnimationFromBundlePath("public/\(normalized)") {
            preloadedAnimations[normalized] = animation
            return animation
        }

        throw LottieSplashscreenError.animationNotFound(normalized)
    }

    private func normalizeAnimationName(_ animationName: String) -> String {
        if animationName.hasSuffix(".json") {
            return String(animationName.dropLast(5))
        }
        return animationName
    }

    private func loadAnimationFromBundlePath(_ bundlePath: String) -> LottieAnimation? {
        let nsPath = bundlePath as NSString
        let fileName = nsPath.lastPathComponent
        let parentPath = nsPath.deletingLastPathComponent
        let subdirectory = parentPath == "." ? nil : parentPath

        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json", subdirectory: subdirectory) else {
            return nil
        }

        return LottieAnimation.filepath(url.path)
    }

    private func cancelAutoHide() {
        autoHideTask?.cancel()
        autoHideTask = nil
    }
}

extension UIColor {
    static func fromHex(_ hex: String?) -> UIColor {
        guard var value = hex?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else {
            return UIColor.black
        }

        if value.hasPrefix("#") {
            value.removeFirst()
        }

        guard value.count == 6 || value.count == 8 else {
            return UIColor.black
        }

        var rgba: UInt64 = 0
        guard Scanner(string: value).scanHexInt64(&rgba) else {
            return UIColor.black
        }

        if value.count == 6 {
            return UIColor(
                red: CGFloat((rgba & 0xFF0000) >> 16) / 255.0,
                green: CGFloat((rgba & 0x00FF00) >> 8) / 255.0,
                blue: CGFloat(rgba & 0x0000FF) / 255.0,
                alpha: 1.0
            )
        }

        return UIColor(
            red: CGFloat((rgba & 0xFF000000) >> 24) / 255.0,
            green: CGFloat((rgba & 0x00FF0000) >> 16) / 255.0,
            blue: CGFloat((rgba & 0x0000FF00) >> 8) / 255.0,
            alpha: CGFloat(rgba & 0x000000FF) / 255.0
        )
    }
}
