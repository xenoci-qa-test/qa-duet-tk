// swift-tools-version:5.9
import PackageDescription

let package = Package(
  name: "Hello",
  platforms: [.iOS(.v16), .macOS(.v13)],
  products: [.library(name: "Hello", targets: ["Hello"])],
  targets: [
    .target(name: "Hello"),
    .testTarget(name: "HelloTests", dependencies: ["Hello"])
  ]
)
