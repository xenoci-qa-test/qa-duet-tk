// swift-tools-version:5.9
import PackageDescription

let package = Package(
  name: "QAMac",
  platforms: [.macOS(.v14)],
  targets: [.executableTarget(name: "QAMac")]
)
