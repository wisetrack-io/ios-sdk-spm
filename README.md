# WiseTrack iOS SDK

The WiseTrack SDK is a powerful analytics tool for tracking user interactions, events, and application metrics in iOS applications. It provides a simple interface to initialize tracking, log events, manage SDK settings, and retrieve analytics data such as ID For Advertising (IDFA).

## Table of Contents

- [Requirements](#requirements)
- [Installation](#installation)
- [Initialization](#initialization)
- [Basic Usage](#basic-usage)
  - [WebView Integration](#webview-integration)
  - [Enabling/Disabling the SDK](#enablingdisabling-the-sdk)
  - [Requesting App Tracking Transparency (ATT) Authorization](#requesting-app-tracking-transparency-att-authorization)
  - [Starting/Stopping Tracking](#startingstopping-tracking)
  - [Uninstall Detection and Setting Push Notification Tokens](#uninstall-detection-and-setting-push-notification-tokens)
  - [Logging Custom Events](#logging-custom-events)
  - [Screen Tracking (User Journey)](#screen-tracking-user-journey)
  - [Setting Log Levels](#setting-log-levels)
- [Deep Linking](#deep-linking)
  - [Configure Deep Link Settings](#configure-deep-link-settings)
  - [Direct Deep Linking](#direct-deep-linking)
  - [Deferred Deep Linking](#deferred-deep-linking)
- [Advanced Usage](#advanced-usage)
  - [Retrieving IDFA](#retrieving-idfa)
  - [Retrieving Deep Links](#retrieving-deep-links)
  - [Customizing SDK Behavior](#customizing-sdk-behavior)
- [Troubleshooting](#troubleshooting)
- [License](#license)

## Requirements

- iOS 15.0 or later
- Xcode 16.0 or later

## Installation

Install the binary SDK with Swift Package Manager.

If you previously installed WiseTrack through CocoaPods, remove the WiseTrack pod from your `Podfile` and run `pod install` before adding the Swift package.

1. In Xcode, choose **File > Add Package Dependencies**.
2. Enter `https://github.com/wisetrack-io/ios-sdk-spm.git` in the package search field.
3. Choose version `3.0.0` or later and click **Add Package**.
4. Add the `WiseTrackLib` library product to your app target.

If your project uses a `Package.swift` manifest, add the package to `dependencies`:

```swift
.package(url: "https://github.com/wisetrack-io/ios-sdk-spm.git", from: "3.0.0")
```

Then add `.product(name: "WiseTrackLib", package: "ios-sdk-spm")` to your target's dependencies.

Import the SDK where you use it.

```swift
import WiseTrackLib
```

If your app requests App Tracking Transparency authorization, add `NSUserTrackingUsageDescription` to the app's `Info.plist` with a description of why your app requests tracking permission.

## Initialization

To start using the WiseTrack SDK, initialize it with a configuration object in your `AppDelegate` or `SceneDelegate`.

⚠️ **Important:** It is highly recommended to call `initialize` **before your application fully launches**, inside your `AppDelegate` or `SceneDelegate`.
If you cannot do this, you **must call the following method before the application launch** to avoid runtime errors:

```swift
WiseTrack.shared.prepareInitialization()
```

### Example: AppDelegate

```swift
import UIKit
import WiseTrackLib

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        // Initialize WiseTrack SDK
        WiseTrack.shared.initialize(with: WTInitialConfig(
            appToken: "your-app-token",
            clientSecret: "your-client-secret",
            storeName: .appstore,
            environment: .production, // Use .sandbox for testing
            trackingWaitingTime: 5,
            startTrackerAutomatically: true,
            attWaitingInterval: 30, // Wait up to 30 seconds for ATT authorization (optional)
            requestATTAutomatically: true // Automatically request ATT permission (default: true)
        ))
        return true
    }
}
```

### Example: SceneDelegate (iOS 13+)

```swift
import UIKit
import WiseTrackLib

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        // Initialize WiseTrack SDK
        WiseTrack.shared.initialize(with: WTInitialConfig(
            appToken: "your-app-token",
            clientSecret: "your-client-secret",
            storeName: .appstore,
            environment: .production, // Use .sandbox for testing
            trackingWaitingTime: 5,
            startTrackerAutomatically: true,
            attWaitingInterval: 30, // Wait up to 30 seconds for ATT authorization (optional)
            requestATTAutomatically: true // Automatically request ATT permission (default: true)
        ))
    }
}
```

**Note**: Replace `"your-app-token"` and `"your-client-secret"` with the credentials provided by the WiseTrack dashboard.

## Basic Usage

Below are common tasks you can perform with the WiseTrack SDK.

### WebView Integration

If you using webview in your app, you can use `WiseTrackWebBridge` to enabling two-way communication between a WebView and the WiseTrack tracking system. Just call following code to register and enable webview bridge:

```swift
WiseTrackWebBridge.shared.register(webView)
```

### Enabling/Disabling the SDK

You can enable or disable the SDK at runtime.

```swift
// Enable the SDK
WiseTrack.shared.setEnabled(enabled: true)

// Disable the SDK
WiseTrack.shared.setEnabled(enabled: false)
```

### Requesting App Tracking Transparency (ATT) Authorization

The WiseTrack SDK provides flexible ATT (App Tracking Transparency) handling to help you obtain the user's IDFA when available.

By default, the SDK automatically requests ATT permission and waits for the user's response during initialization. This is controlled by two configuration parameters:

- **`attWaitingInterval`**: Maximum time (in seconds) to wait for ATT authorization before proceeding. Default is `30` seconds. Set to `nil` to disable waiting.
- **`requestATTAutomatically`**: Whether the SDK should automatically request ATT permission. Default is `true`.

> **Info.plist:** ATT needs `NSUserTrackingUsageDescription` in your `Info.plist`. Since 2.6.0 the SDK checks it first: without the key it logs an error and skips the request instead of letting iOS terminate the app.

**Example with automatic ATT handling:**

```swift
WiseTrack.shared.initialize(with: WTInitialConfig(
    appToken: "your-app-token",
    clientSecret: "your-client-secret",
    storeName: .appstore,
    environment: .production,
    attWaitingInterval: 30, // Wait up to 30 seconds for ATT
    requestATTAutomatically: true // SDK will automatically request ATT
))
```


If you prefer to control when ATT permission is requested, you can disable automatic requesting:

```swift
WiseTrack.shared.initialize(with: WTInitialConfig(
    appToken: "your-app-token",
    clientSecret: "your-client-secret",
    storeName: .appstore,
    environment: .production,
    attWaitingInterval: 30, // Still wait for ATT, but don't request automatically
    requestATTAutomatically: false // You will request ATT manually
))
```

Then request ATT permission manually at an appropriate time in your app:

```swift
WiseTrack.shared.requestAppTrackingAuthorization { isAuthorized in
    print("Tracking Authorized: \(isAuthorized)")
}
```


If you don't need to wait for ATT authorization, set `attWaitingInterval` to `nil`:

```swift
WiseTrack.shared.initialize(with: WTInitialConfig(
    appToken: "your-app-token",
    clientSecret: "your-client-secret",
    storeName: .appstore,
    environment: .production,
    attWaitingInterval: nil // Don't wait for ATT, proceed immediately
))
```

**Note**: Make sure you have added the `NSUserTrackingUsageDescription` key to your `Info.plist` to explain why your app needs tracking permission (see [Installation](#installation) section).

### Starting/Stopping Tracking

Manually control tracking:

```swift
// Start tracking
WiseTrack.shared.startTracking()

// Stop tracking
WiseTrack.shared.stopTracking()
```

### Uninstall Detection and Setting Push Notification Tokens

Set APNs or FCM tokens for push notifications:

1. **Set up Firebase in your project and add Firebase Messaging dependency**
   Follow the official Firebase documentation to configure FCM in your iOS app:
   👉 [Firebase Cloud Messaging Setup Guide](https://firebase.google.com/docs/cloud-messaging/ios/client)

2. **Fetching FCM Token and Monitor token refresh**
   Retrieve the token directly:

   ```swift
   Messaging.messaging().token { token, _ in
      if let token = token {
        WiseTrack.shared.setFCMToken(token: token)
      }
   }
   ```

   Or monitor token refresh:

   ```swift
   func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
       if let token = fcmToken {
          WiseTrack.shared.setFCMToken(token: token)
       }
   }
   ```

   You can also set user APNs token:

   ```swift
    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        WiseTrack.shared.setAPNSToken(tokenData: deviceToken)
    }
   ```

3. **Implement `didReceiveRemoteNotification` method in your AppDelegate**

   ```swift
   func application(_ application: UIApplication,
                     didReceiveRemoteNotification userInfo: [AnyHashable : Any],
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {

        if WiseTrack.shared.isWiseTrackNotificationPayload(userInfo: userInfo) {
            // WiseTrack handle this notification
            completionHandler(.newData)
            return
        }
        // Handle your app's custom notifications here if needed
   }
   ```

4. **Enable Background Modes for Uninstall Detection**
   To improve uninstall detection reliability, your app must support **Background Fetch** and **Background Processing**.
   You can enable them in two ways:

   - **Using Xcode Capabilities tab**:
     Go to your project target → **Signing & Capabilities** → **Background Modes** and enable:

     - _Background fetch_
     - _Background processing_

   - **Manually via `Info.plist`**:
     Add the following keys:

     ```xml
     <key>UIBackgroundModes</key>
     <array>
        <string>fetch</string>
        <string>processing</string>
        <string>remote-notification</string>
     </array>
     ```

5. **Register WiseTrack Background Task Identifier**
   For background task scheduling, add the WiseTrack task identifier to your `Info.plist`:

   ```xml
   <key>BGTaskSchedulerPermittedIdentifiers</key>
   <array>
       <string>io.wisetrack.sdk.bgtask</string>
   </array>
   ```

### Logging Custom Events

Log custom or revenue events:

```swift
// Log a default event
WiseTrack.shared.trackEvent(WTEvent.default(for: "Custom Event", params: [
    "key-str": .string("value"),
    "key-num": .num(1.1),
    "key-bool": .bool(true)
]))

// Log a revenue event
WiseTrack.shared.trackEvent(WTEvent.revenue(
    for: "Purchase",
    currency: .USD,
    amount: 9.99,
    params: [
        "item": .string("Premium Subscription")
    ]
))
```

**Note:** Event names and parameter keys are limited to 50 characters, parameter values to 100 characters.

### Screen Tracking (User Journey)

WiseTrack SDK provides screen tracking to build user journey analytics. You can use **manual**, **automatic (UIKit)**, or **SwiftUI** approaches.

#### Manual Screen Tracking

Track screens explicitly anywhere in your code:

```swift
WiseTrack.shared.trackScreen(WTScreen(
    name: "product_detail",
    displayName: "Product Detail",
    params: [
        "product_id": .string("SKU-123"),
        "price": .num(29.99)
    ]
))
```

#### Automatic Screen Tracking (UIKit)

Enable automatic tracking in your SDK configuration. By default, it's already enabled:

```swift
WiseTrack.shared.initialize(with: WTInitialConfig(
    appToken: "your-app-token",
    clientSecret: "your-client-secret",
    storeName: .appstore,
    environment: .production,
    screenTrackingConfig: WTScreenAutoTrackingConfig(
        enabled: true,                    // Enable auto-tracking (default: true)
        autoTrackViewControllers: true,   // Track UIViewController appearances (default: true)
        trackModalsAsScreens: true,       // Track modals as separate screens (default: true)
        excludedScreenNames: ["SplashVC"], // Exclude specific VCs by class name
        excludedClassPrefixes: ["_UI", "UIInput"], // Exclude system VCs (default)
        stripSuffixes: ["ViewController", "Controller"] // Clean screen names (default)
    )
))
```

To provide custom screen names or properties from a ViewController, implement `WTScreenDataProvider`:

```swift
class ProductViewController: UIViewController, WTScreenDataProvider {
    var screenName: String { "product_detail" }
    var screenDisplayName: String? { "Product Detail" }
    var screenProperties: [String: WTParam]? {
        ["product_id": .string(productId)]
    }
}
```

To exclude a specific ViewController from auto-tracking, conform to `WTNoTrack`:

```swift
class SplashViewController: UIViewController, WTNoTrack {
    // This screen will NOT be tracked automatically
}
```

#### SwiftUI Screen Tracking

**View Modifier** — track any SwiftUI view as a screen:

```swift
struct HomeView: View {
    var body: some View {
        VStack { Text("Welcome") }
            .trackScreen("home_screen", displayName: "Home", properties: [
                "source": .string("deep_link")
            ])
    }
}
```
**Tab View** — automatically track tab switches:

```swift
@State private var selectedTab = 0

TabView(selection: $selectedTab) {
    Text("Home").tabItem { Label("Home", systemImage: "house") }.tag(0)
    Text("Search").tabItem { Label("Search", systemImage: "magnifyingglass") }.tag(1)
}
.trackTabSelection($selectedTab, nameProvider: { tab in
    switch tab {
    case 0: return "tab_home"
    case 1: return "tab_search"
    default: return "tab_unknown"
    }
}, displayName: { tab in
    switch tab {
    case 0: return "Home Tab"
    case 1: return "Search Tab"
    default: return nil
    }
}, properties: { tab in
    ["tab_index": .num(Double(tab))]
})
```

**Navigation Stack** (iOS 16+) — automatically track navigation changes:

```swift
@State private var path: [String] = []

NavigationStack(path: $path) {
    // Your navigation content
}
.trackNavigation($path, nameProvider: { items in
    guard let last = items.last else { return "nav_root" }
    return "nav_\(last)"
}, displayName: { items in
    items.last.map { "Page: \($0)" }
}, properties: { items in
    ["depth": .num(Double(items.count))]
})
```

**Tracked Sheet** — track sheet presentations:

```swift
.trackedSheet(
    item: $selectedItem,
    screenName: { item in "detail_\(item.id)" },
    screenDisplayName: { item in item.title },
    screenProperties: { item in ["category": .string(item.category)] }
) { item in
    DetailView(item: item)
}
```

#### WebView Screen Tracking

Track URL navigation in WKWebView as screen events:

```swift
import WiseTrackLib
import WebKit

class MyViewController: UIViewController {
    private let webViewTracker = WTWebViewTracker()
    private var webView: WKWebView!

    override func viewDidLoad() {
        super.viewDidLoad()
        webView = WKWebView(frame: view.bounds)
        view.addSubview(webView)

        // Attach tracker — each URL change becomes a screen event
        webViewTracker.attach(to: webView)
    }

    deinit {
        webViewTracker.detach()
    }
}
```

#### Disabling Screen Tracking

To completely disable automatic screen tracking:

```swift
WiseTrack.shared.initialize(with: WTInitialConfig(
    appToken: "your-app-token",
    clientSecret: "your-client-secret",
    storeName: .appstore,
    environment: .production,
    screenTrackingConfig: nil  // Disable auto screen tracking
))
```

You can still call `WiseTrack.shared.trackScreen(...)` manually even when auto-tracking is disabled.

### Setting Log Levels

Control the verbosity of SDK logs:

```swift
WiseTrack.shared.setLogLevel(.debug) // Options: .error, .warning, .info, .debug
```

### Diagnostics for AI Coding Agents

While an AI coding agent (Claude Code, Codex, Cursor, ...) integrates or debugs the SDK, pass
`agentDiagnostics: true` together with `environment: .sandbox`:

```swift
WiseTrack.shared.initialize(with: WTInitialConfig(
    appToken: "your-app-token",
    clientSecret: "your-client-secret",
    environment: .sandbox,
    agentDiagnostics: true // remove before release
))
```

The SDK then prints one `[WT-AGENT] {json}` line per step to the console, whatever the log level:
init, every `/config` and `/auth` answer with the server's `error_code` and `error_details`, queued
requests and rejected events. The WiseTrack MCP server reads these lines. They never contain the
client secret, tokens, the IDFA or parameter values. In production only one `diagnostics_disabled`
line is printed. Wrapper SDKs can receive the lines with `WiseTrack.shared.setAgentDiagnosticsListener`.

---

## Deep Linking

WiseTrack SDK supports both direct deep linking (when the app is already installed) and deferred deep linking (when the app is installed after clicking a link). This section guides you through setting up and handling deep links in your iOS application.

### Configure Deep Link Settings

Before implementing deep link handling in code, you need to configure your Xcode project to support deep links.

#### 1. Configure Universal Links (Recommended)

Universal Links allow your app to respond to `https://` links.

**Step 1: Add Associated Domains**

1. Open your Xcode project
2. Select your app target
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability** and add **Associated Domains**
5. Add your domains with the `applinks:` prefix:

   ```
   applinks:yourdomain.com
   applinks:*.yourdomain.com
   ```

**Step 2: Create `apple-app-site-association` file**

Create a file named `apple-app-site-association` (no file extension) and host it on your domain at:

```
https://yourdomain.com/.well-known/apple-app-site-association
```

Example content:

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appID": "TEAM_ID.com.yourcompany.yourapp",
        "paths": ["*"]
      }
    ]
  }
}
```

Replace `TEAM_ID` with your Apple Developer Team ID and update the bundle identifier.

#### 2. Configure Custom URL Schemes

Custom URL Schemes allow your app to respond to custom protocol links like `yourapp://`.

1. In Xcode, select your app target
2. Go to the **Info** tab
3. Expand **URL Types**
4. Click **+** to add a new URL Type
5. Fill in the fields:
   - **Identifier**: `$(PRODUCT_BUNDLE_IDENTIFIER)`
   - **URL Schemes**: `yourapp` (without `://`)
   - **Role**: `Editor`

Now your app can handle links like `yourapp://path/to/content`.

#### 3. Enable Deep Linking in SDK Configuration

Make sure to enable deep linking when initializing the SDK:

```swift
WiseTrack.shared.initialize(with: WTInitialConfig(
    appToken: "your-app-token",
    clientSecret: "your-client-secret",
    storeName: .appstore,
    environment: .production,
    deeplinkEnabled: true  // ✅ Enable deep linking
))
```

---

### Direct Deep Linking

Direct deep linking handles links when your app is already installed. The implementation varies based on your app's architecture.

#### UIKit Apps Using AppDelegate

For apps using the traditional AppDelegate lifecycle:

```swift
import UIKit
import WiseTrackLib

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    // MARK: - Handle Universal Links
    // Receive universal link when app is installed
    // and link opens app from "not running" or background state.
    func application(_ application: UIApplication,
                     continue userActivity: NSUserActivity,
                     restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {

        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
              let url = userActivity.webpageURL else {
            return false
        }

        print("🌐 Universal Link Received: \(url.absoluteString)")

        // Pass to WiseTrack for attribution
        WiseTrack.shared.handleDeepLink(with: url)

        // Handle your app's navigation here
        // ...

        return true
    }

    // MARK: - Handle Custom URL Schemes
    // Receive app scheme deep link when app is installed
    // and link opens app from "not running", background, or foreground state.
    func application(_ app: UIApplication,
                     open url: URL,
                     options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {

        print("📱 Custom URL Received: \(url.absoluteString)")

        // Pass to WiseTrack for attribution
        WiseTrack.shared.handleDeepLink(with: url)

        // Handle your app's navigation here
        // ...

        return true
    }
}
```

#### UIKit Apps Using SceneDelegate

For apps using the modern SceneDelegate lifecycle (iOS 13+):

```swift
import UIKit
import WiseTrackLib

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    // MARK: - Handle Deep Links When App Launches
    // Receive universal link or app scheme deep link when app is installed
    // and link opens app from "not running" state.
    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {

        guard let _ = (scene as? UIWindowScene) else { return }

        // Handle Universal Link when app launches from "not running" state
        if let userActivity = connectionOptions.userActivities.first,
           userActivity.activityType == NSUserActivityTypeBrowsingWeb,
           let url = userActivity.webpageURL {

            print("🌐 Universal Link (Launch): \(url.absoluteString)")
            WiseTrack.shared.handleDeepLink(with: url)
            return
        }

        // Handle Custom URL when app launches from "not running" state
        if let urlContext = connectionOptions.urlContexts.first {
            let url = urlContext.url
            print("📱 Custom URL (Launch): \(url.absoluteString)")
            WiseTrack.shared.handleDeepLink(with: url)
        }
    }

    // MARK: - Handle Universal Links (Background/Foreground)
    // Receive universal link when app is installed
    // and link opens app from background state.
    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
              let url = userActivity.webpageURL else {
            return
        }

        print("🌐 Universal Link (Active): \(url.absoluteString)")
        WiseTrack.shared.handleDeepLink(with: url)
    }

    // MARK: - Handle Custom URL Schemes (Background/Foreground)
    // Receive app scheme deep link when app is installed
    // and link opens app from background
    // or foreground state.
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else { return }

        print("📱 Custom URL (Active): \(url.absoluteString)")
        WiseTrack.shared.handleDeepLink(with: url)
    }
}
```

#### SwiftUI Apps

For SwiftUI apps, you'll need to create an AppDelegate and use the `.onOpenURL` modifier:

**Step 1: Create AppDelegate.swift**

```swift
import UIKit
import WiseTrackLib

class AppDelegate: NSObject, UIApplicationDelegate {

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {

        // Initialize WiseTrack SDK
        WiseTrack.shared.initialize(with: WTInitialConfig(
            appToken: "your-app-token",
            clientSecret: "your-client-secret",
            storeName: .appstore,
            environment: .production,
            deeplinkEnabled: true
        ))

        return true
    }

    // Handle Universal Links
    func application(_ application: UIApplication,
                     continue userActivity: NSUserActivity,
                     restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {

        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
              let url = userActivity.webpageURL else {
            return false
        }

        print("🌐 Universal Link: \(url.absoluteString)")
        WiseTrack.shared.handleDeepLink(with: url)

        return true
    }
}
```

**Step 2: Update Your App File**

```swift
import SwiftUI
import WiseTrackLib

@main
struct YourApp: App {

    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @State private var selectedProduct: String?
    @State private var promoCode: String?

    var body: some Scene {
        WindowGroup {
            ContentView(
                selectedProduct: $selectedProduct,
                promoCode: $promoCode
            )
            .onOpenURL { url in
                print("📱 Deep Link: \(url.absoluteString)")

                // Pass to WiseTrack
                WiseTrack.shared.handleDeepLink(with: url)

                // Handle navigation here ..
            }
        }
    }
}
```

#### Using Deep Link Callback

You can register a callback to be notified when deep links are received. Only WiseTrack links (with the `wt_click_id` query parameter) and deferred links reach it; route other links in your own handler:

```swift
// Register callback
WiseTrack.shared.onDeeplinkReceived { url, isDeferred in
    print("Deep Link Received: \(url.absoluteString)")
    print("Is Deferred: \(isDeferred)")

    // Handle the deep link
    if isDeferred {
        // This is a deferred deep link (from a new install)
        print("User clicked link before installing app")
    } else {
        // This is a direct deep link
        print("User clicked link with app installed")
    }

    // Your navigation logic here
}
```

---

### Deferred Deep Linking

Deferred deep linking allows users who don't have your app installed to click a link, install your app from the App Store, and then be directed to their intended content when they first open the app.

#### How It Works

1. User clicks a deep link (but doesn't have your app installed)
2. User is redirected to the App Store
3. User installs and opens your app
4. WiseTrack SDK fetches the deferred deep link from the server
5. Your app receives the deep link via callback
6. You can handle the link after onboarding/login (if needed)

#### Implementation

The WiseTrack SDK automatically handles deferred deep link lookup when the app is first launched. You just need to register a callback to receive and handle the deferred deep link.

**Basic Example:**

```swift
import WiseTrackLib

class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        // Initialize SDK
        WiseTrack.shared.initialize(with: WTInitialConfig(
            appToken: "your-app-token",
            clientSecret: "your-client-secret",
            deeplinkEnabled: true
        ))

        // Register deferred deep link callback
        WiseTrack.shared.onDeeplinkReceived { url, isDeferred in
            if isDeferred {
                print("📥 Deferred Deep Link: \(url.absoluteString)")

                // Check if onboarding is complete
                if UserDefaults.standard.bool(forKey: "hasCompletedOnboarding") {
                    // Handle immediately
                    self.handleDeepLink(url)
                } else {
                    // Store for later (after onboarding)
                    UserDefaults.standard.set(url.absoluteString, forKey: "pendingDeepLink")
                }
            } else {
                // Direct deep link
                self.handleDeepLink(url)
            }
        }

        return true
    }

    private func handleDeepLink(_ url: URL) {
        // Your navigation logic
    }
}
```

**Full Example with Onboarding:**

```swift
import UIKit
import WiseTrackLib

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        // Initialize WiseTrack
        WiseTrack.shared.initialize(with: WTInitialConfig(
            appToken: "your-app-token",
            clientSecret: "your-client-secret",
            deeplinkEnabled: true
        ))

        // Setup deferred deep link handling
        setupDeferredDeepLinking()

        return true
    }

    private func setupDeferredDeepLinking() {
        WiseTrack.shared.onDeeplinkReceived { [weak self] url, isDeferred in
            guard let self = self else { return }

            print("🔗 Deep Link Received: \(url.absoluteString)")
            print("📦 Is Deferred: \(isDeferred)")

            if isDeferred {
                // Deferred deep link from new install
                self.handleDeferredDeepLink(url)
            } else {
                // Regular deep link
                self.handleDeepLink(url)
            }
        }
    }

    private func handleDeferredDeepLink(_ url: URL) {
        let hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")

        if hasCompletedOnboarding {
            // Onboarding complete - handle immediately
            print("✅ Onboarding complete, handling deep link now")
            handleDeepLink(url)
        } else {
            // Store for after onboarding
            print("⏳ Storing deep link for after onboarding")
            UserDefaults.standard.set(url.absoluteString, forKey: "pendingDeepLink")

            // Optionally show a loading indicator or message
            DispatchQueue.main.async {
                // Show message: "Loading your content..."
            }
        }
    }

    private func handleDeepLink(_ url: URL) {
        let components = URLComponents(url: url, resolvingAgainstBaseURL: true)

        // Parse and navigate
        if let path = components?.path {
            if path.contains("/products/") {
                let productId = path.replacingOccurrences(of: "/products/", with: "")
                navigateToProduct(productId)
            } else if path.contains("/campaign") {
                navigateToCampaign()
            }
        }

        // Handle promo codes
        if let queryItems = components?.queryItems {
            for item in queryItems {
                if item.name == "promo_code", let code = item.value {
                    applyPromoCode(code)
                }
            }
        }
    }

    private func navigateToProduct(_ productId: String) {
        // Navigate to product
    }

    private func navigateToCampaign() {
        // Navigate to campaign
    }

    private func applyPromoCode(_ code: String) {
        // Apply promo code
    }
}
```

**Handle Stored Deep Link After Onboarding:**

```swift
class OnboardingViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // Setup onboarding UI
    }

    func completeOnboarding() {
        // Mark onboarding as complete
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")

        // Check for pending deep link
        if let pendingDeepLinkString = UserDefaults.standard.string(forKey: "pendingDeepLink"),
           let pendingDeepLink = URL(string: pendingDeepLinkString) {

            print("✅ Onboarding complete, handling stored deep link")

            // Remove from storage
            UserDefaults.standard.removeObject(forKey: "pendingDeepLink")

            // Handle the deep link
            handleDeepLink(pendingDeepLink)
        } else {
            // No pending deep link, show main screen
            showMainScreen()
        }
    }

    private func handleDeepLink(_ url: URL) {
        // Parse and navigate based on URL
        let components = URLComponents(url: url, resolvingAgainstBaseURL: true)

        if let path = components?.path, path.contains("/products/") {
            let productId = path.replacingOccurrences(of: "/products/", with: "")
            navigateToProduct(productId)
        }
    }

    private func navigateToProduct(_ productId: String) {
        // Navigate to product screen
    }

    private func showMainScreen() {
        // Show main app screen
    }
}
```

#### Retrieving Stored Deep Links

You can also retrieve deep links programmatically:

```swift
// Get the last received deep link
if let lastDeepLink = WiseTrack.shared.getLastDeeplink() {
    print("Last Deep Link: \(lastDeepLink)")
}

// Get the deferred deep link (from new install)
if let deferredDeepLink = WiseTrack.shared.getDeferredDeeplink() {
    print("Deferred Deep Link: \(deferredDeepLink)")
}
```

---

## Advanced Usage

### Retrieving IDFA

Get the Identifier for Advertisers (IDFA):

```swift
if let idfa = WiseTrack.shared.getIDFA() {
    print("IDFA: \(idfa)")
} else {
    print("IDFA not available (user denied tracking)")
}
```

**Note:** This requires user authorization via App Tracking Transparency. Call `requestAppTrackingAuthorization` first.

### Retrieving Deep Links

Retrieve stored deep link information:

```swift
// Get last deep link received
if let lastDeepLink = WiseTrack.shared.getLastDeeplink() {
    print("Last Deep Link: \(lastDeepLink)")
}

// Get deferred deep link (from server)
if let deferredDeepLink = WiseTrack.shared.getDeferredDeeplink() {
    print("Deferred Deep Link: \(deferredDeepLink)")
}
```

### Customizing SDK Behavior

You can customize the SDK behavior through the `WTInitialConfig` parameters:

```swift
let config = WTInitialConfig(
    appToken: "your-app-token",              // Required: Your unique app token
    clientSecret: "your-client-secret",      // Required: Your client secret
    storeName: .appstore,                    // Store distribution (.appstore, .sibche, .other, etc.)
    environment: .production,                // Environment (.production, .sandbox)
    logLevel: .debug,                        // Log level (.error, .warning, .info, .debug)
    trackingWaitingTime: 5,                  // Delay before starting tracking (seconds)
    startTrackerAutomatically: true,         // Auto-start tracking
    customDeviceId: nil,                     // Optional: Custom device identifier
    defaultTracker: nil,                     // Optional: Default tracker/campaign name
    deeplinkEnabled: true                    // Enable deep linking support
)

WiseTrack.shared.initialize(with: config)
```

### Destroying the SDK

If you need to completely tear down the SDK and release resources:

```swift
WiseTrack.shared.destroy()
```

**Note:** After calling `destroy()`, you'll need to call `initialize` again to use the SDK.

---

## Troubleshooting

### SDK Issues

- **SDK not initializing**: Ensure the `appToken` and `clientSecret` are correct and the network is reachable.
- **Tracking not working**: Verify that `setEnabled(true)` is called and ATT authorization is granted (iOS 14+).
- **Logs not appearing**: Set the log level to `.debug` for detailed output.

### Deep Linking Issues

- **Universal Links not working**:

  - Verify `apple-app-site-association` file is accessible at `https://yourdomain.com/.well-known/apple-app-site-association`
  - Check that Associated Domains are correctly configured in Xcode
  - Ensure the Team ID and Bundle ID match in the AASA file
  - Test on a real device (Universal Links don't work in Simulator for external domains)

- **Custom URL Schemes not working**:

  - Verify URL Types are configured in Xcode Info.plist
  - Check that the URL scheme doesn't conflict with other apps
  - Test with: `xcrun simctl openurl booted "yourapp://test"`

- **Deferred Deep Links not received**:
  - Ensure `deeplinkEnabled: true` in SDK configuration
  - Check network connectivity
  - Verify the callback is registered before the SDK fetches deferred data
  - Check SDK logs for errors

### Testing Deep Links

**Test Universal Links:**

```bash
# In Terminal (with Simulator running)
xcrun simctl openurl booted "https://yourdomain.com/products/123"
```

**Test Custom URL Schemes:**

```bash
# In Terminal (with Simulator running)
xcrun simctl openurl booted "yourapp://products/123?promo_code=SAVE20"
```

**Test in Safari:**
Create an HTML file and open it in Safari:

```html
<!DOCTYPE html>
<html>
  <body>
    <a href="https://yourdomain.com/products/123">Universal Link</a><br />
    <a href="yourapp://products/123">Custom URL</a>
  </body>
</html>
```

---

For further assistance, contact support at [support@wisetrack.io](mailto:support@wisetrack.io).

## License

The WiseTrack SDK is proprietary software licensed under a commercial agreement. See [LICENSE](LICENSE) for details.
