// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SCLAlertViewObjC",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "SCLAlertViewObjC",
            type: .dynamic,
            targets: ["SCLAlertViewObjC"]
        )
    ],
    targets: [
        .target(
            name: "SCLAlertViewObjC",
            path: "SCLAlertView",
            publicHeadersPath: ".",
            cSettings: [
                .headerSearchPath("."),
            ]
        )
    ]
)
