# NhipKey for macOS

[Tiếng Việt](../README.md) · [Download the preview](https://github.com/18c11003/NhipKey/releases)

A native Vietnamese input source for macOS 13+ built in Swift with InputMethodKit. It supports Telex and VNI, two tone placement conventions, undo by keystroke and per-app pass-through. No Accessibility or Input Monitoring permission is requested.

## Try it first

Unzip the release, open **NhipKey Studio.app**, select the **ABC** keyboard in macOS, and switch off other Vietnamese typing utilities. In Studio choose Telex and type `Tooi yeeu tieengs Vieetj!` to see **Tôi yêu tiếng Việt!**. For VNI, type `To6i ye6u tie61ng Vie65t!`. Studio has its own settings and writes to the clipboard only when you click **Sao chép**.

The preview is ad hoc signed and has not been notarized by Apple. macOS may block downloaded apps. To build from inspected source with Xcode Command Line Tools and Swift 5.9+, run `./scripts/build.sh` from the repository root. The two Universal apps appear in `dist/`.

## Add the input source

1. In Finder press **⌘⇧G**, go to `~/Library/Input Methods/`, and copy **NhipKey.app** there. Keep Studio elsewhere.
2. Save your work, sign out and sign back in. In **System Settings → Keyboard → Text Input → Edit → +**, look for **Vietnamese → NhipKey** and add it.
3. Select NhipKey in the macOS input menu. Use that menu to switch layouts, enable modern tone placement or pass through the active app. Delete undoes one key. Escape inserts the original spelling.

To remove it, switch to ABC, remove NhipKey from Input Sources, move the input method bundle to Trash and sign out and back in.

## Privacy and limitations

The input source keeps up to 32 keys in the active composition. Only settings and pass-through app IDs are stored in preferences. Neither app includes network requests or typing logs. Some editors underline marked text. The syllable filter can misclassify names and short English words. Only Unicode output is supported.

Please [report a reproducible case](https://github.com/18c11003/NhipKey/issues/new/choose) using synthetic examples without personal information.

## License

[GNU GPL version 3 only](../LICENSE), without warranty to the extent permitted by law. See [copyright and credits](../NOTICE.txt). Each release ZIP includes the corresponding source and build scripts in `Source/`.
