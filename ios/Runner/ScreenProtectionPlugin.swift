import Flutter
import UIKit

/// Bridges iOS screen-capture / screenshot / app-switcher privacy to Flutter.
///
/// iOS cannot fully block screenshots. This plugin:
/// - Streams `UIScreen.isCaptured` (recording / mirroring / AirPlay)
/// - Forwards screenshot notifications for app-side warnings
/// - Shows a native black privacy window while resigning active so the
///   app-switcher snapshot does not leak course / video content
final class ScreenProtectionPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  private var eventSink: FlutterEventSink?
  private var capturedObserver: NSObjectProtocol?
  private var screenshotObserver: NSObjectProtocol?
  private var resignActiveObserver: NSObjectProtocol?
  private var becomeActiveObserver: NSObjectProtocol?
  private var privacyWindow: UIWindow?

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = ScreenProtectionPlugin()

    let method = FlutterMethodChannel(
      name: "elite_academy/screen_protection",
      binaryMessenger: registrar.messenger()
    )
    method.setMethodCallHandler(instance.handle)

    let events = FlutterEventChannel(
      name: "elite_academy/screen_protection_events",
      binaryMessenger: registrar.messenger()
    )
    events.setStreamHandler(instance)

    instance.startObservers()
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isScreenCaptured":
      result(UIScreen.main.isCaptured)
    case "isCaptureBlocked":
      // iOS cannot block screenshots; recording is mitigated via overlays.
      result(false)
    case "enableSecureFlag":
      result(false)
    case "showPrivacyCover":
      showPrivacyCover()
      result(nil)
    case "hidePrivacyCover":
      hidePrivacyCover()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    eventSink = events
    events([
      "type": "captureState",
      "isCaptured": UIScreen.main.isCaptured,
    ])
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  private func startObservers() {
    if capturedObserver == nil {
      capturedObserver = NotificationCenter.default.addObserver(
        forName: UIScreen.capturedDidChangeNotification,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        self?.emitCaptureState()
      }
    }

    if screenshotObserver == nil {
      screenshotObserver = NotificationCenter.default.addObserver(
        forName: UIApplication.userDidTakeScreenshotNotification,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        self?.eventSink?([
          "type": "screenshot",
        ])
      }
    }

    // Native cover for app switcher — applied as early as possible.
    if resignActiveObserver == nil {
      resignActiveObserver = NotificationCenter.default.addObserver(
        forName: UIApplication.willResignActiveNotification,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        self?.showPrivacyCover()
      }
    }

    if becomeActiveObserver == nil {
      becomeActiveObserver = NotificationCenter.default.addObserver(
        forName: UIApplication.didBecomeActiveNotification,
        object: nil,
        queue: .main
      ) { [weak self] _ in
        self?.hidePrivacyCover()
        self?.emitCaptureState()
      }
    }
  }

  private func emitCaptureState() {
    eventSink?([
      "type": "captureState",
      "isCaptured": UIScreen.main.isCaptured,
    ])
  }

  private func showPrivacyCover() {
    if privacyWindow != nil {
      privacyWindow?.isHidden = false
      return
    }

    let window: UIWindow
    if let scene = UIApplication.shared.connectedScenes
      .compactMap({ $0 as? UIWindowScene })
      .first(where: { $0.activationState == .foregroundActive })
      ?? UIApplication.shared.connectedScenes
        .compactMap({ $0 as? UIWindowScene }).first
    {
      window = UIWindow(windowScene: scene)
    } else {
      window = UIWindow(frame: UIScreen.main.bounds)
    }

    window.windowLevel = .alert + 1
    window.backgroundColor = .black
    window.rootViewController = UIViewController()
    window.rootViewController?.view.backgroundColor = .black
    window.isHidden = false
    privacyWindow = window
  }

  private func hidePrivacyCover() {
    privacyWindow?.isHidden = true
    privacyWindow = nil
  }

  deinit {
    if let capturedObserver {
      NotificationCenter.default.removeObserver(capturedObserver)
    }
    if let screenshotObserver {
      NotificationCenter.default.removeObserver(screenshotObserver)
    }
    if let resignActiveObserver {
      NotificationCenter.default.removeObserver(resignActiveObserver)
    }
    if let becomeActiveObserver {
      NotificationCenter.default.removeObserver(becomeActiveObserver)
    }
    hidePrivacyCover()
  }
}
