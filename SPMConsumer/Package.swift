// swift-tools-version:5.9
// CI only: proves an app can depend on SCLAlertViewObjC through SPM and use it from Swift.
import PackageDescription

let package = Package(
    name: "SPMConsumer",
    platforms: [.iOS(.v15)],
    dependencies: [.package(path: "..")],
    targets: [
        .target(name: "SPMConsumer", dependencies: [.product(name: "SCLAlertViewObjC", package: "SCLAlertView")])
    ]
)
