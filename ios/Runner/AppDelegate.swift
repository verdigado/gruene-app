import Flutter
import UIKit
import FirebaseCore

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "MfaSetupLinkPlugin") {
      MfaSetupLinkPlugin.register(with: registrar)
    }
  }
}

/// Hand MFA setup links (`https://app.gruene.de/mfa-setup#url=<activation token url>`) to Flutter in the background.
/// Normal deep linking would change the currently open route/in-app browser.
/// If the link launches the app, hand it to Flutter's deep linking normally instead, see `router.dart`.
class MfaSetupLinkPlugin: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate {
  private let channel: FlutterMethodChannel

  init(channel: FlutterMethodChannel) {
    self.channel = channel
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "de.gruene.wkapp/mfa_setup_link", binaryMessenger: registrar.messenger())
    let instance = MfaSetupLinkPlugin(channel: channel)
    // Keeps the instance alive, as scene delegates are only referenced weakly
    registrar.publish(instance)
    registrar.addSceneDelegate(instance)
  }

  @objc(scene:continueUserActivity:)
  func scene(_ scene: UIScene, continue userActivity: NSUserActivity) -> Bool {
    guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
      let url = userActivity.webpageURL,
      url.path == "/mfa-setup"
    else {
      return false
    }
    channel.invokeMethod("onLink", arguments: url.absoluteString)
    return true
  }
}
