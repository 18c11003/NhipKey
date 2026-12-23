# Đóng góp cho NhipKey · Contributing

Bạn có thể giúp bằng một ví dụ gõ sai, một bản dịch rõ hơn hoặc một thay đổi nhỏ trong bộ gõ. Dùng câu tự đặt, không đính kèm lịch sử gõ, nội dung khách hàng, khóa API hay ảnh có thông tin cá nhân.

- [Lỗi gõ trên macOS](https://github.com/18c11003/NhipKey/issues/new?template=typing.yml) · Ghi rõ ứng dụng, chế độ VI/EN, kiểu gõ và phím kết thúc từ.
- [Lỗi thư viện Swift hoặc Web](https://github.com/18c11003/NhipKey/issues/new?template=sdk.yml) · Gửi ví dụ tối thiểu có thể chạy lại.
- [Thảo luận ý tưởng](https://github.com/18c11003/NhipKey/discussions) · Nêu tình huống thực tế trước khi đề xuất thêm quy tắc.

## Việc đầu tiên · First contributions

1. **Kiểm tra một từ đa nghĩa.** Thử `app laf gif` và `please save the gif` trên [Playground](https://18c11003.github.io/NhipKey/). Tìm một cặp câu mới, ghi cả trường hợp cần giữ tiếng Anh và trường hợp cần chuyển dấu.
2. **Đối chiếu hai SDK.** Chạy [ví dụ tích hợp](docs/SDK.md) trên môi trường của bạn. Nếu kết quả khác nhau, thu gọn ví dụ và mô tả lựa chọn kiểu gõ.
3. **Cải thiện tài liệu.** Thử làm theo [hướng dẫn tiếng Việt](docs/GUIDE.md) hoặc [English guide](docs/EN.md) từ đầu và sửa bước còn thiếu.

## Sending a change

Search [existing issues](https://github.com/18c11003/NhipKey/issues) first. For larger changes, agree on the intended behavior in a discussion. Fork the repository, create a branch from `main`, and keep each pull request focused on one change. Vietnamese and English are both welcome.

| Area | Start here | Verify locally |
| --- | --- | --- |
| Swift engine | [Composer](Sources/Core/Composer.swift), [language hints](Sources/Core/Bilingual.swift), [public API](Sources/Core/NhipKey.swift) | Run `swift build -c release` and exercise the changed API in a consumer using the [SDK guide](docs/SDK.md). |
| Web SDK | [typing.js](docs/typing.js), [type declarations](docs/typing.d.ts) | Run `npm pack --dry-run`, then try the example below and the Playground. |
| macOS | [Input method](Sources/InputMethod), [Studio](Sources/Studio) | On a Mac with command line tools run `./scripts/build.sh`. Test in a disposable text field, including backspace, Space and Esc. |
| Guides | [Vietnamese](docs/GUIDE.md), [English](docs/EN.md) | Check linked sections and run changed examples. |

```sh
node -e 'const {compose} = require("./docs/typing.js"); console.log(compose("banj ddang fix bug gif"))'
python3 -m http.server 8080 --bind 127.0.0.1 --directory docs
```

Open [the local Playground](http://127.0.0.1:8080/) and use ABC or EN. Stop the server with Ctrl+C. Try both Telex and VNI and include a nearby case that should remain unchanged. Explain any intentional difference between Swift and JavaScript.

In the PR, include the original keys, expected and actual text, affected platforms and any checks you could not run. Keep local verification runners, generated packages and personal settings out of the diff. Include attribution for any third-party data and check compatibility with [GPL-3.0-only](LICENSE). The maintainer reviews changes before merging. Keep feedback specific and respectful.
