// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "FitForm",
    platforms: [
        .iOS(.v17),
    ],
    products: [
        .library(name: "FitForm", targets: ["FitForm"]),
    ],
    targets: [
        .target(
            name: "FitForm",
            path: "FitForm"
        ),
        .testTarget(
            name: "FitFormTests",
            dependencies: ["FitForm"],
            path: "Tests"
        ),
    ]
)
