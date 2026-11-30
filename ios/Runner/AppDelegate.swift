import Flutter
import UIKit
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Background sync (Workmanager). The identifier must match BGTaskSchedulerPermittedIdentifiers in Info.plist
    // and `backgroundTaskId()` in lib/core/services/background_sync.dart: "<bundle id>.sync".
    let syncTaskId = (Bundle.main.bundleIdentifier ?? "com.example.fieldservice") + ".sync"
    WorkmanagerPlugin.registerPeriodicTask(withIdentifier: syncTaskId)
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
