import Foundation
import Capacitor
import UIKit

@objc(LottieSplashscreenPlugin)
public class LottieSplashscreenPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "LottieSplashscreenPlugin"
    public let jsName = "LottieSplashscreen"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "show", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "hide", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "preload", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "setAnimation", returnType: CAPPluginReturnPromise)
    ]

    private let implementation = LottieSplashscreen()
    private var launchShowConfig: LottieShowConfig?
    private var hasAutoShownOnLaunch = false
    private var launchShowRetries = 0
    private let launchShowRetryLimit = 20
    private let launchShowRetryDelayMs = 80
    private var launchSafetyHideMs = 7000

    override public func load() {
        super.load()
        configureLaunchBehavior()
        showLaunchSplashIfNeeded()
    }

    @objc func show(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            guard let hostView = self.bridge?.viewController?.view else {
                call.reject("Unable to access host view")
                return
            }

            let animationName = call.getString("animationName") ?? self.implementation.defaultAnimationName
            let loop = call.getBool("loop") ?? true
            let speed = CGFloat(call.getDouble("speed") ?? 1.0)
            let backgroundColor = UIColor.fromHex(call.getString("backgroundColor"))
            let autoHideMs = call.getInt("autoHideMs")

            let config = LottieShowConfig(
                animationName: animationName,
                loop: loop,
                speed: speed,
                backgroundColor: backgroundColor,
                autoHideMs: autoHideMs
            )

            do {
                try self.implementation.show(in: hostView, config: config)
                call.resolve()
            } catch {
                call.reject("Failed to show splash", nil, error)
            }
        }
    }

    @objc func hide(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            let fadeOutMs = call.getInt("fadeOutMs") ?? 180
            self.implementation.hide(fadeOutMs: max(fadeOutMs, 0))
            call.resolve()
        }
    }

    @objc func preload(_ call: CAPPluginCall) {
        guard let animationName = call.getString("animationName"), !animationName.isEmpty else {
            call.reject("animationName is required")
            return
        }

        DispatchQueue.main.async {
            do {
                try self.implementation.preload(animationName: animationName)
                call.resolve()
            } catch {
                call.reject("Failed to preload animation", nil, error)
            }
        }
    }

    @objc func setAnimation(_ call: CAPPluginCall) {
        guard let animationName = call.getString("animationName"), !animationName.isEmpty else {
            call.reject("animationName is required")
            return
        }

        DispatchQueue.main.async {
            self.implementation.setAnimation(name: animationName)
            call.resolve()
        }
    }

    private func configureLaunchBehavior() {
        let config = getConfig()
        let launchAutoShow = config.getBoolean("launchAutoShow", true)
        guard launchAutoShow else {
            return
        }

        let animationName = config.getString("launchAnimationName", implementation.defaultAnimationName) ?? implementation.defaultAnimationName
        let loop = config.getBoolean("launchLoop", true)
        let backgroundColor = UIColor.fromHex(config.getString("launchBackgroundColor", "#000000"))
        let autoHideValue = config.getInt("launchAutoHideMs", 2500)
        let safetyHideValue = config.getInt("launchSafetyHideMs", 7000)
        let speed = resolveLaunchSpeed(config: config)

        implementation.defaultAnimationName = normalizeAnimationName(animationName)
        launchSafetyHideMs = max(safetyHideValue, 0)
        launchShowConfig = LottieShowConfig(
            animationName: animationName,
            loop: loop,
            speed: speed,
            backgroundColor: backgroundColor,
            autoHideMs: autoHideValue > 0 ? autoHideValue : nil
        )
    }

    private func resolveLaunchSpeed(config: PluginConfig) -> CGFloat {
        let configJSON = config.getConfigJSON()
        if let speedNumber = configJSON["launchSpeed"] as? NSNumber {
            return CGFloat(truncating: speedNumber)
        }

        if let speedString = config.getString("launchSpeed"),
           let speed = Double(speedString) {
            return CGFloat(speed)
        }

        let intSpeed = config.getInt("launchSpeed", 1)
        return CGFloat(intSpeed)
    }

    private func showLaunchSplashIfNeeded() {
        guard !hasAutoShownOnLaunch, let config = launchShowConfig else {
            return
        }

        DispatchQueue.main.async {
            guard !self.hasAutoShownOnLaunch else {
                return
            }

            guard let hostView = self.bridge?.viewController?.view else {
                self.retryLaunchSplashIfNeeded()
                return
            }

            do {
                try self.implementation.show(in: hostView, config: config)
                self.hasAutoShownOnLaunch = true
                self.scheduleLaunchSafetyHideIfNeeded()
            } catch {
                self.implementation.hide(fadeOutMs: 0)
                self.hasAutoShownOnLaunch = true
            }
        }
    }

    private func retryLaunchSplashIfNeeded() {
        guard launchShowRetries < launchShowRetryLimit else {
            return
        }

        launchShowRetries += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(launchShowRetryDelayMs)) {
            self.showLaunchSplashIfNeeded()
        }
    }

    private func normalizeAnimationName(_ animationName: String) -> String {
        if animationName.hasSuffix(".json") {
            return String(animationName.dropLast(5))
        }

        return animationName
    }

    private func scheduleLaunchSafetyHideIfNeeded() {
        guard launchSafetyHideMs > 0 else {
            return
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(launchSafetyHideMs)) {
            self.implementation.hide(fadeOutMs: 0)
        }
    }
}
