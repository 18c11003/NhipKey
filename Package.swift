// swift-tools-version: 5.9
// SPDX-License-Identifier: GPL-3.0-only

import PackageDescription

let package = Package(
    name: "NhipKey",
    products: [.library(name: "NhipKeyCore", targets: ["NhipKeyCore"])],
    targets: [
        .target(name: "NhipKeyCore", path: "Sources/Core", exclude: ["KeyboardOptions.swift"])
    ]
)
