# NhipKey for macOS

[Tiếng Việt](../README.md) · [Download the preview](https://github.com/18c11003/NhipKey/releases)

A native Vietnamese input source for macOS 13+ built in Swift with InputMethodKit. It supports Telex and VNI, two tone placement conventions, undo by keystroke and per-app pass-through. No Accessibility or Input Monitoring permission is requested.

## Try it first

Unzip the release, open **NhipKey Studio.app**, select the **ABC** keyboard in macOS, and switch off other Vietnamese typing utilities. In Studio choose Telex and type `Tooi yeeu tieengs Vieetj!` to see **Tôi yêu tiếng Việt!**. For VNI, type `To6i ye6u tie61ng Vie65t!`. Studio has its own settings and writes to the clipboard only when you click **Sao chép**.

The preview is ad hoc signed and has not been notarized by Apple. macOS may block downloaded apps. To build from inspected source with Xcode Command Line Tools and Swift 5.9+, run `./scripts/build.sh` from the repository root. The two Universal apps appear in `dist/`.

## Add the input source

1. Open **NhipKey Studio.app** and click **Cài bộ gõ**. Studio verifies the bundled input method and copies it to `~/Library/Input Methods/` for the current user.
2. If Studio shows **Cần thêm nguồn nhập**, click **Mở Bàn phím…**. In **System Settings → Keyboard → Text Input → Edit → +**, search for **NhipKey** under Vietnamese and click **Add**. If it is missing, save your work and sign out and back in.
3. Select NhipKey in the macOS input menu. Use that menu for Telex or VNI, tone placement and per-app pass-through. Delete undoes one key. Escape inserts the original spelling. If an app still shows raw keys, reselect NhipKey or reopen the app.

To update, quit the old Studio and click **Cập nhật bộ gõ** in the new one. Sign out and back in if the old version stays active. To remove, select ABC, click **Gỡ…** in Studio and confirm. Remove NhipKey from Input Sources first if macOS keeps it active.

## Switch languages in 0.3.0

Keep **NhipKey** selected in macOS. In a text field, press **Control + Shift** and release both keys to switch between **VI** (Vietnamese) and **EN** (pass-through). Pressing another key during the chord cancels the switch.

Click **VI** or **EN** in the menu bar to toggle Vietnamese or choose **Telex** or **VNI**. Picking a layout enables Vietnamese. Click **–** and choose **Chọn NhipKey** to return from another input source. The macOS input menu also lists these settings when NhipKey is active.

**Ghi nhớ theo ứng dụng** remembers the language and layout for each app by default. Uncheck it to share one setting across apps. Uncheck **Phím tắt Ctrl + Shift** to disable the shortcut.

## Compatibility in 0.2.0

On Apple Silicon, 162-key Telex and VNI runs produced the expected text in Chrome 159, VS Code 1.142 and Word 16.115.3 Search. VS Code and Word initially showed raw keys after setup. The runs succeeded after reopening VS Code and refocusing Word. The saved UTF-8 file matched exactly. Word was in View Only mode, so editing the document body remains unverified. Intel builds have not been run on hardware.

## Privacy and limitations

The input source keeps up to 32 keys in the active composition. Preferences store settings and app IDs for per-app choices. Neither app includes network requests or typing logs. Some editors underline marked text. The syllable filter can misclassify names and short English words. Only Unicode output is supported.

Please [report a reproducible case](https://github.com/18c11003/NhipKey/issues/new/choose) using synthetic examples without personal information.

## License

[GNU GPL version 3 only](../LICENSE), without warranty to the extent permitted by law. See [copyright and credits](../NOTICE.txt). Each release ZIP includes the corresponding source and build scripts in `Source/`.
