# NhipKey for macOS

[Tiếng Việt](../README.md) · [Download 0.31.0 for Apple Silicon and Intel](https://github.com/18c11003/NhipKey/releases/download/v0.31.0/NhipKey-0.31.0-macOS.dmg)

A native Vietnamese input source for macOS 13+ built in Swift with InputMethodKit. It supports Telex and VNI, two tone placement conventions, undo by keystroke and per-app pass-through. Normal typing requires neither Accessibility nor Input Monitoring.

## Integrate or contribute

Use [NhipKeyCore and the Web SDK](SDK.md) for offline Telex and VNI input. SDK 0.21.1 is based on the 0.21.0 app. [Find a first contribution](../CONTRIBUTING.md) or [report an SDK issue](https://github.com/18c11003/NhipKey/issues/new?template=sdk.yml).

## Native Flow · macOS 0.31.0 preview

**Chrome address bar fix.** Press **⌘L** and type `ddawng nhaapj` in Vietnamese Telex mode. You should see **đăng nhập** even when Chrome suggests a URL after the first `d`.

**Smart Bilingual 4.0** uses local context rules. Try `nghe nhacj Queen` → **nghe nhạc Queen**, `queen maatj khaaur` → **quên mật khẩu** and `guiwr file theme.json` → **gửi file theme.json**. **Smooth Typing 3.0** rechecks inline text after pauses and before expanding macros to avoid overwriting changes.

**Developer Mode 3.0** protects Markdown code spans and commands such as `git switch -c theme`. Experimental focus detection for Cursor and Windsurf has a separate opt-in from VS Code. With focus detection enabled, you can also opt into English for search and bilingual Vietnamese for chat. These features require Accessibility and rely on UI classes exposed by each app. Check the indicator before typing a command.

**Smart Typing** offers manual, safe and balanced spelling correction. Optional dictionary suggestions track up to 16 word and app pairs in memory. After three explicit recoveries, choose to save, skip or mute the suggestion. Only confirmed rules persist.

**Studio → Typing Lab** lets you compare eight prompts. Switch input methods yourself and select the matching label. Try [Battle in your browser](https://18c11003.github.io/NhipKey/battle/) for a one-minute round with a downloadable score card. Scores include human typing time.

[Run 152,000 browser cases](https://18c11003.github.io/NhipKey/benchmark/) to compare the web preview with the Web SDK. The score covers templates and isolated words. It does not measure native keyboard latency or cursor behavior.

In TextEdit, select **VI**, **Smart Bilingual** and **Telex**. Type `tra tuwf car vaf car nhaf` and press Space to get **tra từ car và cả nhà**. For a single English word, press **Option + Shift + Space** before typing it.

Inline typing is enabled by default in Safari, Spotlight, Chrome and TextEdit. In Studio, open **Smart Typing** to adjust phrase recognition and spelling corrections, or **Ứng dụng** for per-app options. [More about Smart Typing](#smart-typing)

## English Mastery · 0.20.0 preview

[Look up **develop**](https://18c11003.github.io/NhipKey/learn/#dict/develop) or press **⇧⌘L** in NhipKey Studio. Press **⌘K** in a lesson for quick lookup. The macOS Services menu also accepts selected English words in supporting apps.

- Search 50,000 entries, 5,000 word combinations, 1,000 multiword verbs and 500 idioms or expressions. Estimated IPA is labelled. Visual cues use emoji and topic symbols. Oxford and Cambridge links open external sites. [Data credits](learn/credits.txt).
- Review eight flashcard formats on a local FSRS-6 schedule. Practise spelling and word families. Topic lists are project selections.
- Explore 1,000 touch typing lessons and a keyboard error heatmap.
- [Read a text PDF](https://18c11003.github.io/NhipKey/learn/#reader), TXT or Markdown locally. Practise with MP4 and matching SRT/VTT captions.
- Complete five daily challenges and export a 30-day keepsake. Speaking is self-reported. Progress is local to each app or browser.

### Personal English Coach

[How fast can you type English?](https://18c11003.github.io/NhipKey/learn/#sprint) Take the 60-second test and share a link or a README badge.

- Identify contrasting sounds and stressed syllables, practise with the microphone off and revisit missing words after local recognition.
- Try word choice, gap filling and six levels of dictation. Repeat just the missed prompts.
- Generate QWERTY drills from your key errors, finger groups and missed words.
- Preview seven days of flashcard reviews. Each card adjusts to your ratings.
- Practise 30 code snippets and add your progress to GitHub. Badges are snapshots of self-reported results.

[Try touch typing](https://18c11003.github.io/NhipKey/learn/) or [look up a word](https://18c11003.github.io/NhipKey/learn/#dict). In Studio, press **⇧⌘L** for the same lessons offline. Switch to ABC or EN for raw keystrokes. Navigation labels can switch to English. Instructions are in Vietnamese.

- [Practise pronunciation](https://18c11003.github.io/NhipKey/learn/#speak) with 100 word pairs, 500 words and 200 sentences. Record and compare with a local voice. Recordings are temporary unless you export them. Word matching requires on-device recognition. Studio uses the recording and the browser asks you to speak again. Scores measure word overlap after alignment, not pronunciation quality.
- [Shadow a dialogue](https://18c11003.github.io/NhipKey/learn/#shadow), loop lines A–B, take the second role or rebuild a sentence.
- [Pick a goal](https://18c11003.github.io/NhipKey/learn/#journey) or try the 30-day English for Developers track.
- [Listen and type](https://18c11003.github.io/NhipKey/learn/#listen) using 3,000 lines in 400 dialogues based on 30 patterns, local MP3/WAV with SRT/VTT captions, individual words or saved vocabulary. Replay with Shift + Enter and check with Enter. Missed words go into your review queue.
- Filter by level where available (7,198 headwords). Import or export saved words as CSV or JSON.
- Set a daily goal, practise weak keys and compare 7 or 30 days of typing speed. Reminders work while the learning page is open.
- Practise with 1,000 QWERTY lessons, personal best replays, per-second rhythm charts, finger prompts and drills for missed keys.
- Search 50,000 entries by English or Vietnamese, with IPA for one or both accents, local speech where available, examples or phrases for 15,000 entries and 327 word-specific emoji.
- [Review missed words](https://18c11003.github.io/NhipKey/learn/#review) in four modes. Two consecutive correct answers retire a word from the notebook.
- [Play the daily challenge](https://18c11003.github.io/NhipKey/learn/#race) with English, code, dictation and vocabulary. Share self-reported results via a URL, PNG or README badge.
- [Flip a flashcard](https://18c11003.github.io/NhipKey/learn/#cards) with Space, then rate recall with 1–4 to schedule the next review. Choose English, Vietnamese, listening, picture, cloze or read-aloud prompts.
- Type [five words a day](https://18c11003.github.io/NhipKey/learn/#today), track your streak and check the last seven days.
- Save a word, type it and practise its example where available.
- Race for 15–120 seconds in English, code, Telex or VNI. Share a challenge link to compare self-reported scores on the same prompts.
- Track the last 100 results locally and export a PNG. Studio and the browser store progress separately.

[Data sources and credits](learn/credits.txt)

## Smart Productivity · 0.12.0 preview

[Try NhipKey in your browser](https://18c11003.github.io/NhipKey/). Switch between Telex and VNI, test bilingual examples or compare tone placement. JavaScript runs locally without sending your input to a server. The preview uses a smaller vocabulary and can differ from the native Swift engine.

In Studio, press **Shift + Command + P** for **Tiện ích nhanh**. Search 79 emoji and symbols in Vietnamese, save custom text or code snippets, and click a result to copy it. Smart Context lets you set browser and IDE defaults while keeping app-specific overrides. It identifies apps by bundle ID. The optional IDE focus feature still needs Accessibility.

**Clipboard history is off by default.** If you enable it for the current Studio session, it polls the system clipboard once a second, including while in the background, and keeps up to 20 new plain-text entries of at most 4 KiB each in memory for 15 minutes. Turn it off or quit Studio to clear history. Unmarked secrets can be captured, so disable it before copying sensitive data.

## Text Rescue

Forgot to switch to Vietnamese? Open **Cứu văn bản** in Studio with **Shift + Command + R**. Try `Minhf ddax fix bug` → **Mình đã fix bug**. Choose Telex or VNI, review individual changes with **Duyệt từng từ…**, then copy the result. **Bỏ dấu** strips Vietnamese accents and **Tạo slug** creates a lowercase ASCII slug.

In apps supporting macOS Services, select text and choose **Services → Cứu văn bản với NhipKey** for a separate preview. No input source installation or Accessibility access is required for Text Rescue. The conversion runs locally on up to 16 KiB of UTF-8 plain text. It needs the original tone keys, can misinterpret English, and leaves the source document untouched.

## Smart Typing

- **Automatic VS Code terminal detection** is off by default. Turn off manual Terminal Mode, enable detection in Studio → Smart Typing and grant **NhipKey** Accessibility access if you choose. On macOS 27.3 and later, NhipKey requests access specifically to VS Code. To request access again or enable Insiders, open the NhipKey input menu in that app and choose **Cho phép NhipKey nhận diện terminal…**. The detector checks the focused control’s UI classes in the foreground Code or Insiders process. It never reads terminal commands. Check for `> EN` before entering commands. Switching back to the editor restores its previous mode. Manual mode takes priority if enabled.
- **Smart Bilingual** uses nearby words to distinguish Vietnamese syllables from English phrases and technical terms. For example, `banj ddang fix bug gif` becomes **bạn đang fix bug gì**, while `please save the gif` stays in English. After an English cue, `ser` can stay visible as you type `server`. Pressing Space after `ser` still produces **sẻ**. Press Escape before finishing a word to keep the original keys.
- **Option + Escape** immediately after Space restores the original keys in compatible text fields. Undo keeps the last eligible word or phrase and its previous spelling in memory for up to four seconds. On request it checks the exact range, text and caret before replacing anything. It is disabled in VS Code, Spotlight and known terminals.
- The **VI/EN indicator** appears near the caret or pointer for 0.65 seconds. Choose independent **oa, oe, uy** tone positions for Telex and VNI.

## Compatibility and manual Terminal Mode

Open the DMG or unzip the ZIP, then launch **NhipKey Studio**. In **Tương thích** (Compatibility), use the VI/EN buttons to switch languages per app. **Tự động** selects the recommended checks. **Cơ bản** reduces additional range checks. **Tăng cường** enables the app-specific checks.

| Input surface | Previous 0.9.0 tests on macOS 27.3 |
| --- | --- |
| VS Code integrated terminal | 300/300 lines matched in the final automated run (100 each in Telex, VNI and EN) |
| VS Code editor | 20/20 automated editor ↔ terminal cycles matched |
| Word Search | 60/60 automated examples matched |
| Word document body | Unverified, View Only |
| Spotlight | 100/100 automated query cycles matched |

In VS Code, switch **Terminal Mode** on manually in the menu bar or Studio. It starts in `> EN` for commands and blocks macros even if you switch to `> VI` for Vietnamese. The mode applies to all VS Code windows, including the editor. Turn it off when returning to the editor to restore its prior language. The optional automatic mode is separate.

## Getting started

Start with **Bắt đầu**. Put Studio in `~/Applications` using **Đặt vào Applications** and reopen that copy. Install the input source with **Cài bộ gõ**, then click **Chọn NhipKey**. Check the TextEdit language and type `tieengs Vieetj` followed by Space in a new document.

In **Gõ thử**, choose a word below the result. **Luôn giữ nguyên** keeps the original keys. **Luôn gõ tiếng Việt** forces conversion in bilingual and developer modes. **Bỏ** removes the rule. These actions save immediately. Enabled macros take precedence on Space. **Sao chép ca lỗi…** previews a report based only on your Studio example and settings. Review the text before copying and sharing it.

[15-second Studio demo](https://github.com/18c11003/NhipKey/releases/download/v0.8.0/demo.gif) · [Compatibility notes](COMPATIBILITY.md)

## Try it first

Open the DMG or extract the ZIP, open **NhipKey Studio.app**, select the **ABC** keyboard in macOS, and switch off other Vietnamese typing utilities. In Studio open **Gõ thử**, choose Telex and type `Tooi yeeu tieengs Vieetj!` to see **Tôi yêu tiếng Việt!**. For VNI, type `To6i ye6u tie61ng Vie65t!`. The preview has independent controls. Studio writes to the clipboard when you explicitly copy an item, result or report.

The preview is ad hoc signed and has not been notarized by Apple. macOS may block downloaded apps. To build from inspected source with Xcode Command Line Tools and Swift 5.9+, run `./scripts/build.sh` from the repository root. The two Universal apps appear in `dist/`.

## Add the input source

1. Open **NhipKey Studio.app** and click **Cài bộ gõ**. Studio verifies the bundled input method and copies it to `~/Library/Input Methods/` for the current user.
2. If Studio shows **Cần thêm nguồn nhập**, click **Mở Bàn phím…**. In **System Settings → Keyboard → Text Input → Edit → +**, search for **NhipKey** under Vietnamese and click **Add**. If it is missing, save your work and sign out and back in.
3. Select NhipKey in the macOS input menu. Use that menu for Telex or VNI, tone placement and per-app pass-through. Delete undoes one key. Escape inserts the original spelling. If an app still shows raw keys, reselect NhipKey or reopen the app.

To update, quit the old Studio and click **Cập nhật bộ gõ** in the new one. Sign out and back in if the old version stays active. To remove, select ABC, choose **Cài đặt chung → ⋯ → Gỡ bộ gõ…** in Studio and confirm. Remove NhipKey from Input Sources first if macOS keeps it active.

## New in 0.7.0

Open **Ứng dụng** in Studio to manage per-app language, layout, typing mode, macro permission and cursor checks. Add another .app with **Thêm ứng dụng…**. Turning off app memory shares language, layout and mode while retaining app-specific macro and cursor rules.

Use **Gõ tắt & macro → Xuất… / Nhập…** to move all templates through [plain JSON](GUIDE.md#cấu-hình-và-trao-đổi-macro). Keep existing entries or replace matching triggers. Invalid data and duplicate triggers within a file are rejected before saving. The file and merged list must fit within 4 MiB. Treat exported files as private.

Keep Studio at `~/Applications/NhipKey Studio.app`. **Cập nhật** checks GitHub for updates daily while Studio is running. Checks include preview releases by default. Automatic installation requires opting in. Studio verifies an Ed25519 signature before extracting the ZIP and backs up installed applications in `~/Library/Application Support/NhipKey/Backups/`. Reopen Studio and sign out and back in for the updated input source. The project signature is separate from Apple notarization.

On Apple Silicon, automated keystrokes through the installed input source produced the expected Telex, VNI and macro results in Chrome 159, VS Code 1.150 and Word 16.115.3 Search. Word was in View Only mode. VS Code previously dropped letters during continuous range checks. It now checks at edits, pauses and boundaries. Saved text matched the test at both 12 and 38 ms requested intervals.

## Settings and macros

Open **VI/EN → Cài đặt NhipKey…** or press **⌘,** in Studio. Choose a default layout under **Cài đặt chung**. Per-app layout overrides take precedence when enabled.

Under **Phím tắt**, choose Control + Shift, Control + Option or Option + Shift. Optionally add Space or a letter by its US keyboard position. macOS or a host app may intercept a shortcut. **Mặc định** restores Control + Shift.

Open **Gõ tắt & macro → Thử mẫu ghi chú → Lưu**. With VI active in TextEdit, type `ghc` then Space to insert the current local date, time and a line break. Create your own templates with **Thêm mới**. Use 2–32 ASCII letters for a case-insensitive trigger and up to 8,192 UTF-8 bytes for its content. The tokens `{{date}}`, `{{time}}` and `{{newline}}` expand once. You can disable the trailing space. Avoid storing secrets in local preferences.

Type the trigger at the start of a composition session or after whitespace. Press Escape before Space to keep the original keys. Templates take precedence over personal dictionary entries. Expansion is disabled in EN, Studio, Terminal, iTerm2 and Ghostty. Use EN in embedded terminals. In the 0.8.0 preview, two automated VI runs in VS Code 1.151.0 lost the initial V in `Vieetj`. See the [compatibility report](COMPATIBILITY.md) for 0.9.0.

On Apple Silicon, Chrome switched both ways with Control + Shift + V and expanded the date template only in VI. Escape, email and path samples stayed literal. A follow-up check of an edited greeting was interrupted by a window change. Physical input was reported to work in TextEdit while automated keystrokes stayed raw. Word, VS Code and Intel hardware were not retested for 0.6.0.

## Typing stability in 0.5.0

NhipKey checks marked text at word boundaries, on edits and after pauses. It guards against nested commits and tries to finish the word when Command is pressed. Smart Bilingual also recognizes final uppercase Telex tone keys and keeps words like `queue`, `busy` and `two` literal.

Chrome 159 matched a 324-key run, editing after an emoji, tone correction and rich-text line breaks. One early field transition dropped a letter. Five consecutive Tab transitions passed on the final build. Physical ⌘A worked during composition. Automated input sometimes committed the word without selecting all. Check for a selection before replacing text. Physical Telex worked in TextEdit. Automated input sometimes stayed raw in TextEdit and Pages. Word and VS Code were not retested on this version.

In three alternating runs per version on the same Apple Silicon Mac, the median of the per-run mean processing times fell from 983 to 554 ns per key. Each run replayed 11 sentences 3,600 times using an in-process mock editor. These measurements exclude interprocess calls and display latency. See the [measurement details](COMPATIBILITY.md).

## Mixing languages

Choose a mode from **VI/EN** in the target app. Settings in the Studio preview are independent, except for the personal dictionary.

- **Smart Bilingual** is the default in Chrome, TextEdit and most apps. Type `Minhf ddax fix bug` to get **Mình đã fix bug**.
- **Developer Mode** adds common code terms and identifier patterns. VS Code, Xcode and JetBrains IDEs use it by default. Try `os user_id fooBar as POST // chaof banj` to get **os user_id fooBar as POST // chào bạn**.
- **Thuần Việt** keeps the 0.3.0 behavior. Word and Pages start here. Terminal, iTerm2 and Ghostty start in EN without a prior override.

In either new mode, use **Esc** for the raw spelling and **Shift + Space** to force Vietnamese with a trailing space. Hold **Fn** for temporary pass-through where supported. In Studio, choose **Từ điển cá nhân** to add case-insensitive words to keep literal. Save with **Lưu** and switch away and back to reload.

The local word lists and heuristics can miss short words or the first part of a domain. There is no IDE syntax parser. Use EN when exact input is critical. The 0.4.0 preview was exercised in TextEdit, Chrome, VS Code and Studio on Apple Silicon. Some initial automated input stayed raw until the app regained focus.

## Switch languages

Keep **NhipKey** selected in macOS. In a text field, press **Control + Shift** and release both keys to switch between **VI** (Vietnamese) and **EN** (pass-through). Pressing another key during the chord cancels the switch.

Click **VI** or **EN** in the menu bar to toggle Vietnamese or choose **Telex** or **VNI**. Picking a layout enables Vietnamese. Click **–** and choose **Chọn NhipKey** to return from another input source. The macOS input menu also lists these settings when NhipKey is active.

**Ghi nhớ theo ứng dụng** remembers the language and layout for each app by default. Uncheck it to share one setting across apps. Uncheck **Phím tắt Ctrl + Shift** to disable the shortcut.

## Compatibility in 0.2.0

On Apple Silicon, 162-key Telex and VNI runs produced the expected text in Chrome 159, VS Code 1.142 and Word 16.115.3 Search. VS Code and Word initially showed raw keys after setup. The runs succeeded after reopening VS Code and refocusing Word. The saved UTF-8 file matched exactly. Word was in View Only mode, so editing the document body remains unverified. Intel builds have not been run on hardware.

## Privacy and limitations

The input source keeps up to 32 keys per word. Inline typing may retain the preceding word temporarily and check nearby text and caret positions before applying corrections. Preferences store settings, custom words and text templates you explicitly enter and app IDs for per-app choices. The input source runs offline. Studio checks GitHub for releases and downloads updates. Neither app logs typed text or sends templates or typing data to GitHub. Some editors underline marked text. The syllable filter can misclassify names and short English words. Only Unicode output is supported.

Please [report a reproducible case](https://github.com/18c11003/NhipKey/issues/new/choose) using synthetic examples without personal information.

## License

[GNU GPL version 3 only](../LICENSE), without warranty to the extent permitted by law. See [copyright and credits](../NOTICE.txt). Each release ZIP includes the corresponding source and build scripts in `Source/`.
