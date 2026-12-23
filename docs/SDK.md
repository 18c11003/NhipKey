# NhipKey SDK

Convert raw Telex or VNI keystrokes offline. The Swift library uses the same composer as the Mac input method. The JavaScript package uses the browser Playground engine. Neither needs a server, a dictionary download or a system keyboard installation.

## Swift Package Manager

Add the dependency in `Package.swift` with Swift tools 5.9 or later.

```swift
dependencies: [
    .package(url: "https://github.com/18c11003/NhipKey.git", exact: "0.21.1")
],
targets: [
    .executableTarget(name: "MyApp", dependencies: [
        .product(name: "NhipKeyCore", package: "NhipKey")
    ])
]
```

In Xcode, add the same repository URL under Package Dependencies, choose version 0.21.1, then link **NhipKeyCore**.

```swift
import NhipKeyCore

let engine = NhipKey()
print(engine.compose("banj ddang fix bug gif")) // bạn đang fix bug gì
print(NhipKey(layout: .vni).compose("tie61ng Vie65t")) // tiếng Việt
print(NhipKey(modern: true).compose("hoaf")) // hoà
```

Telex, `.smart` and traditional tone placement are the defaults. Choose `.vietnamese` to bypass bilingual rules or `.developer` to protect more identifiers. In bilingual modes, `literalWords` and `vietnameseWords` accept case-insensitive sets of raw keystrokes. Literal exceptions win when both sets include a word.

### Editable input

Keep one session per field. Append committed text once and replace the entire preview on each edit. A word can change when its separator arrives.

```swift
var session = engine.makeSession()
var committed = ""
for key in "tieengx" {
    committed += session.append(key)
}
if session.deleteBackward() {
    committed += session.append("s")
}
print(committed + session.markedText) // tiếng
committed += session.finish()
```

If `deleteBackward()` returns false, let the editor delete in committed text and call `reset()`. On focus loss or cursor movement, call `finish()` to commit or `reset()` to discard the preview. Sessions keep the current word and context hints in memory. After 32 ASCII keystrokes a long word passes through literally.

## JavaScript and TypeScript

Install [nhipkey from npm](https://www.npmjs.com/package/nhipkey).

```sh
npm install nhipkey
```

For a verified copy of 0.21.1, download the npm tarball from the [SDK release](https://github.com/18c11003/NhipKey/releases/tag/v0.21.1), verify its SHA-256 and install the local file. This also works when npm blocks direct URL installs with `EALLOWREMOTE`. Run these commands from your project directory on macOS.

```sh
curl -fLO https://github.com/18c11003/NhipKey/releases/download/v0.21.1/nhipkey-0.21.1.tgz &&
echo '5c0331d22ba05684cdc46100febb9a4f49c756a44c5dc2a759bffb45825cca11  nhipkey-0.21.1.tgz' | shasum -a 256 -c - &&
npm install ./nhipkey-0.21.1.tgz
```

```js
import { compose } from "nhipkey";

console.log(compose("banj ddang fix bug gif"));
// { result: "bạn đang fix bug gì", count: 3 }
console.log(compose("tie61ng Vie65t", { vni: true }).result); // tiếng Việt
```

CommonJS users can use `const { compose } = require("nhipkey")`. The optional flags are `vni` (default false), `modern` (false) and `smart` (true). Each call starts fresh. The count measures changed words. The web dictionary is smaller than the Swift dictionary. The browser protects entire address-like tokens and backtick spans, so results can differ around identifiers or punctuation.

### Browser preview

Copy `docs/typing.js` from the package to your site. Use a regular script tag with a plain text field and a separate output. Select a keyboard that sends raw keystrokes.

```html
<label>Raw keys <textarea id="keys">chaof banj</textarea></label>
<output id="preview" for="keys"></output>
<script src="./typing.js"></script>
<script>
  const unbind = NhipKey.bindPreview(
    document.querySelector("#keys"),
    document.querySelector("#preview")
  );
  // Call unbind() when removing the component.
</script>
```

The preview reads the entire field on input, writes plain text and leaves selection and undo to the browser. Use short inputs. Never bind a password field or collect users’ keystrokes for debugging. In a bundled app import `bindPreview` from `nhipkey`.

## Limits and feedback

Both engines need the original tone keys. Ambiguous words can be misread. Review output before replacing source text. The SDK is distributed under [GPL-3.0-only](https://github.com/18c11003/NhipKey/blob/v0.21.1/LICENSE). [Report an SDK issue](https://github.com/18c11003/NhipKey/issues/new?template=sdk.yml) with invented examples or [contribute a change](https://github.com/18c11003/NhipKey/blob/main/CONTRIBUTING.md).
