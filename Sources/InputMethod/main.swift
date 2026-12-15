import Cocoa
import InputMethodKit

let application = NSApplication.shared
let bundle = Bundle.main
guard let identifier = bundle.bundleIdentifier,
      let name = bundle.object(forInfoDictionaryKey: "InputMethodConnectionName") as? String,
      let server = IMKServer(name: name, bundleIdentifier: identifier) else {
    fatalError("NhipKey must run from its input method bundle")
}
withExtendedLifetime(server) { application.run() }
