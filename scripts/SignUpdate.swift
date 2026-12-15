// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Foundation
import CryptoKit

// Maintainer tool. Never bundled in the app, never run by CI.
let fm = FileManager.default
let directory = fm.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/NhipKey Release")
let path = directory.appendingPathComponent("update.ed25519")
let args = CommandLine.arguments
guard args.count == 2 else { print("Usage: swift scripts/SignUpdate.swift --init | <release.zip>"); exit(2) }
if args[1] == "--init" {
    try fm.createDirectory(at: directory, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
    if !fm.fileExists(atPath: path.path) {
        let mask = umask(0o077)
        defer { umask(mask) }
        try Curve25519.Signing.PrivateKey().rawRepresentation.write(to: path, options: .withoutOverwriting)
    }
}
let signer = try Curve25519.Signing.PrivateKey(rawRepresentation: Data(contentsOf: path))
let publicKey = signer.publicKey.rawRepresentation.base64EncodedString()
if args[1] == "--init" { print(publicKey) }
else {
    let pin = try String(contentsOfFile: "Resources/UpdateKey.txt", encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
    guard pin == publicKey else { print("Signing key does not match the published verification key."); exit(1) }
    let zip = URL(fileURLWithPath: args[1])
    let data = try Data(contentsOf: zip)
    let signature = try signer.signature(for: data)
    try signature.write(to: zip.appendingPathExtension("sig"), options: .atomic)
    print("Signed", zip.lastPathComponent)
}
