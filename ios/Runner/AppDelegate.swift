import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    let ok = super.application(application, didFinishLaunchingWithOptions: launchOptions)
    registerDataProtectionChannel()
    return ok
  }

  private func registerDataProtectionChannel() {
    // Window may not be ready synchronously on all iOS versions.
    DispatchQueue.main.async { [weak self] in
      guard
        let controller = self?.window?.rootViewController as? FlutterViewController
      else {
        return
      }

      let channel = FlutterMethodChannel(
        name: "liq.holybible.app/data_protection",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { call, result in
        guard call.method == "excludeFromBackup" else {
          result(FlutterMethodNotImplemented)
          return
        }
        guard
          let args = call.arguments as? [String: Any],
          let path = args["path"] as? String,
          !path.isEmpty
        else {
          result(
            FlutterError(
              code: "INVALID_ARGS",
              message: "path is required",
              details: nil
            )
          )
          return
        }

        var url = URL(fileURLWithPath: path)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        do {
          try url.setResourceValues(values)
          result(true)
        } catch {
          // Path may not exist yet (e.g. WAL before first write) — soft-fail.
          result(false)
        }
      }
    }
  }
}
