// swift-tools-version:5.9
import PackageDescription

let package = Package(
  name: "QATests",
  targets: [
    .target(name: "Calc"),
    .testTarget(name: "CalcTests", dependencies: ["Calc"])
  ]
)
