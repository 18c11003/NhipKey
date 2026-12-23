// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Cocoa
import InputMethodKit

let application = NSApplication.shared
let bundle = Bundle.main
guard let identifier = bundle.bundleIdentifier,
      let name = bundle.object(forInfoDictionaryKey: "InputMethodConnectionName") as? String,
      let server = IMKServer(name: name, bundleIdentifier: identifier) else {
    fatalError("NhipKey must run from its input method bundle")
}
Lexicon.prepareForTyping()
_ = ModeBar.shared
withExtendedLifetime(server) { application.run() }
