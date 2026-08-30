import Flutter
import UIKit

/// Reports whether the binary is running in the iOS Simulator.
///
/// Compile-time `#if targetEnvironment(simulator)` is definitive for Simulator
/// builds. Real-device Release/Debug builds always report false here.
final class DeviceSecurityPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "elite_academy/device_security",
      binaryMessenger: registrar.messenger()
    )
    let instance = DeviceSecurityPlugin()
    channel.setMethodCallHandler(instance.handle)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "checkVirtualDevice":
      let simulator = Self.isSimulator()
      result([
        "isEmulator": false,
        "isSimulator": simulator,
        "isVirtualDevice": simulator,
        "platform": "ios",
      ])
    case "isEmulator":
      result(false)
    case "isSimulator":
      result(Self.isSimulator())
    case "isVirtualDevice":
      result(Self.isSimulator())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private static func isSimulator() -> Bool {
    #if targetEnvironment(simulator)
    return true
    #else
    return false
    #endif
  }
}
