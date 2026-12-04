// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "WiseTrackLib",
    platforms: [.iOS(.v15)],
    products: [.library(name: "WiseTrackLib", targets: ["WiseTrackLib"])],
    targets: [
        .binaryTarget(
            name: "WiseTrackLib",
            url: "https://github.com/wisetrack-io/ios-sdk-spm/releases/download/3.0.0/WiseTrackLib.xcframework.zip",
            checksum: "6062a36f89c335af1e23d8f50233abff433801dc75e60dc13416d9f421b62caa"
        )
    ]
)
