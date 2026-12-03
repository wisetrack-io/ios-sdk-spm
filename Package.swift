// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "WiseTrackLib",
    platforms: [.iOS(.v15)],
    products: [.library(name: "WiseTrackLib", targets: ["WiseTrackLib"])],
    targets: [
        .binaryTarget(
            name: "WiseTrackLib",
            url: "https://github.com/wisetrack-io/ios-sdk-spm/releases/download/2.7.2/WiseTrackLib.xcframework.zip",
            checksum: "a46524d3ecd764e1bb87201a99fe4c1340527e38a367afec028eedc6457a58a8"
        )
    ]
)
