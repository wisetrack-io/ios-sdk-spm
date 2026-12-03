# WiseTrack iOS SDK

This Swift package distributes the proprietary WiseTrack SDK as an XCFramework for iOS devices and simulators.

## Install with Swift Package Manager

Requires iOS 15 or later and Xcode 16 or later.

1. In Xcode, choose **File > Add Package Dependencies**.
2. Enter `https://github.com/wisetrack-io/ios-sdk-spm` and select a published version.
3. Add the `WiseTrackLib` product to your app target, then use `import WiseTrackLib` in Swift.

If your app requests App Tracking Transparency authorization, add `NSUserTrackingUsageDescription` to its `Info.plist`.

See [LICENSE](LICENSE) for distribution and use terms.
