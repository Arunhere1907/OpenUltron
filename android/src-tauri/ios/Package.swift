// swift-tools-version:5.9
// The iPhone side of the Ultron phone app (src/lib.rs registers it on iOS; build.rs links it).

import PackageDescription

let package = Package(
  name: "UltronPlugins",
  platforms: [.macOS(.v10_15), .iOS(.v17)],
  products: [.library(name: "UltronPlugins", type: .static, targets: ["UltronPlugins"])],
  dependencies: [.package(name: "Tauri", path: "../.tauri/tauri-api")],
  targets: [.target(name: "UltronPlugins", dependencies: [.byName(name: "Tauri")], path: "Sources")]
)
