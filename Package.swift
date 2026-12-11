// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "WiseTrackLib",
    platforms: [.iOS(.v15)],
    products: [.library(name: "WiseTrackLib", targets: ["WiseTrackLib"])],
    targets: [
        .binaryTarget(
            name: "WiseTrackLib",
            url: "https://github.com/wisetrack-io/ios-sdk-spm/releases/download/3.0.1/WiseTrackLib.xcframework.zip",
            checksum: "bfe3af4402dc6fe06281340a024bf79df9d721c142cd6db8212f19cfde40a5bb"
        )
    ]
)
