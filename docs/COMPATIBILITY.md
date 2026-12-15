# Kết quả kiểm tra NhipKey

[Trang chủ](../README.md) · [Hướng dẫn](GUIDE.md)

### v0.8.0 · Ready for Everyone

Đã thử trên Apple Silicon với macOS 27.3. Các lượt trong ứng dụng dùng sự kiện phím tự động gửi qua nguồn nhập NhipKey đã cài. Khoảng nghỉ 12 hoặc 38 ms là giá trị yêu cầu giữa các phím. Thời gian thực tế còn phụ thuộc vào ứng dụng và công cụ kiểm tra.

| Ứng dụng | Kết quả quan sát |
| --- | --- |
| Chrome 159.0.8154.59 | Đúng Telex, VNI, macro, Tab qua ba trường, xuống dòng trong vùng soạn thảo định dạng. Thay `•` trong `😀trước • sau` và xoá dấu sai bằng Delete cho đúng “tiếng Việt” ở cả hai tốc độ sau khi sửa. |
| VS Code 1.151.0 | Trong trình soạn thảo, tệp UTF-8 khớp câu hai dòng có `user_id fooBar // chào bạn` và “mình fix bug tiếng Việt”. VNI và macro cũng cho kết quả đúng. |
| Word 16.115.3 | Telex, VNI và macro đúng trong Search. Word chỉ cho xem nên chưa xác minh khi sửa thân tài liệu. |
| Terminal 2.15 | Ở EN mặc định, giữ nguyên phím gốc và hai khoảng trắng liên tiếp khi gửi vào `cat`. |
| VS Code Terminal | **Dùng EN khi nhập lệnh.** Cùng chuỗi gửi vào `cat` ở VI giữ phím gốc và mất chữ V trong `Vieetj` ở hai lượt tự động. EN giữ đúng từng ký tự. Chưa xác định mức ảnh hưởng khi dùng bàn phím thật. Bộ gõ nhận cùng mã ứng dụng cho trình soạn thảo và terminal. |
| Studio | Đã thử sao chép vào thư mục trống, từ chối ghi đè ứng dụng có sẵn, kiểm tra ba bước sau khi cài, lưu và bỏ quy tắc từ, xem trước ca lỗi. |

Chrome từng thay thế từng chữ trong vùng chọn khi trình duyệt còn báo vị trí con trỏ cũ. Bản này kiểm tra vùng đang soạn khi sửa, tạm dừng hoặc kết thúc từ. Khi mô phỏng ⌘A ngay giữa từ, có lượt Chrome chỉ chốt từ. Kiểm tra vùng chọn trước khi nhập thay thế.

Chưa xác minh Spotlight vì công cụ không mở được ô tìm kiếm. Chưa có lượt thử trên phần cứng Intel, tài khoản macOS mới hoặc khảo sát thời gian cài của người mới. GIF minh hoạ giao diện Studio bằng ba chuỗi phím mẫu.

Kiểm tra tại máy gồm 189 ca hồi quy, 51.000 tổ hợp phím và dấu, 438 kiểm tra tính năng, 13 tình huống vùng soạn thảo và 7 ca với NSTextView. Mô phỏng 1.083.600 sự kiện không sai câu trong tập mẫu. Các con số này chỉ mô tả tập kiểm thử.

### v0.7.0 · Apple Silicon

Đã gửi phím tự động qua bộ gõ đang cài trên máy, trong các cửa sổ thử riêng. Trên cả ba ứng dụng, VNI `tie61ng Vie65t cha2o ba5n` cho **tiếng Việt chào bạn**. Một mẫu lời chào xuất và nhập lại bằng mã xử lý JSON đã mở rộng đúng trên cả ba.

| Ứng dụng | Phạm vi đã thử |
| --- | --- |
| Chrome 159 | Telex, VNI, chuyển ô bằng Tab, sửa dấu, xuống dòng trong vùng soạn thảo có định dạng và ba lần câu song ngữ với khoảng nghỉ đặt ở 12 ms mỗi phím. |
| Word 16.115.3 | Telex, VNI và macro trong Search. Word chỉ cho xem nên chưa kiểm tra được phần thân tài liệu. |
| VS Code 1.150 | Khắc phục mất chữ đầu khi kiểm tra vùng soạn trên từng phím. Đã so khớp nội dung tệp hai dòng gồm tên biến, chú thích và tiếng Việt ở 12 và 38 ms mỗi phím. |

Chrome và Word kiểm tra vị trí con trỏ khi gõ tiếp. VS Code kiểm tra khi sửa, chốt hoặc sau khoảng nghỉ để tránh dùng thông tin vị trí chưa kịp cập nhật. Có thể tắt kiểm tra bổ sung trong **Ứng dụng** nếu cần. Chưa thử trên máy Intel. Các khoảng nghỉ là cấu hình của công cụ thử, không phải số đo độ trễ bộ gõ.

### v0.6.0 · Apple Silicon

- **Studio** đã thử chuyển Telex/VNI, đặt phím thêm, khôi phục Ctrl + Shift, mở Cài đặt bằng ⌘, và tạo, lưu, mở lại, sửa, xoá macro.
- **Chrome** chuyển VI → EN → VI bằng Ctrl + Shift + V. Mẫu `ghc` mở rộng ngày giờ và xuống dòng ở VI. EN, Esc và các chuỗi `x@ghc`, `x_ghc`, `/ghc` giữ nguyên. Lượt thử lại sau khi sửa mẫu thành lời chào bị gián đoạn khi đổi cửa sổ.
- **TextEdit** nhận đúng mẫu ngày giờ theo xác nhận khi gõ bằng bàn phím thật. Lượt tự động hiện phím gốc. Chưa thử lại Word, VS Code hoặc máy Intel với bản này.
- **Mô phỏng** qua 438 kiểm tra về phím tắt, macro và ứng dụng, 51.000 tổ hợp dấu, 13 tình huống vùng chọn và 189 ca hồi quy. Lượt chạy 1.083.600 sự kiện khớp các câu mẫu.

### v0.5.0 · Apple Silicon

- **Chrome 159** khớp câu Telex lặp 6 lần (324 phím), chèn giữa câu có emoji, sửa dấu bằng Delete và xuống dòng trong vùng soạn thảo định dạng. Có một lần thiếu chữ đầu sau Tab trong quá trình thử. Năm lượt liên tiếp trên bản cuối đều đúng. ⌘A khi đang soạn từ hoạt động trên bàn phím thật, còn lượt tự động có lúc chỉ chốt từ. Nếu chưa thấy vùng chọn, nhấn lại ⌘A trước khi gõ tiếp.
- **TextEdit** cho `tieengs Vieetj` → **tiếng Việt** trên bàn phím thật. Công cụ tự động có lần chỉ hiện phím gốc trong TextEdit và Pages. Chưa xác minh Pages bằng bàn phím thật hoặc thử lại Word và VS Code trên bản này.
- **Kiểm tra mô phỏng** gồm 13 tình huống thay đổi vùng chọn, sửa từ và chốt lặp, 51.000 tổ hợp chữ, dấu, thứ tự phím và kiểu viết hoa, cùng 189 ca hồi quy. So sánh với v0.4.0 trên 100.000 chuỗi tạo tự động trong chế độ Thuần Việt cho kết quả trùng nhau cả khi đang gõ và sau khi chốt. Phép so sánh này chỉ kiểm tra thay đổi hành vi.

| Xử lý một phím trong mô phỏng | v0.4.0 | v0.5.0 |
| --- | ---: | ---: |
| Trung bình | 983 ns | 554 ns |
| Phân vị 95 | 1.750 ns | 1.125 ns |
| Phân vị 99 | 2.084 ns | 1.292 ns |

Số liệu là trung vị của ba lượt mỗi bản, chạy xen kẽ trên cùng Mac với Swift `-O -whole-module-optimization`. Mỗi lượt lặp 11 câu Telex/VNI 3.600 lần, luân phiên ba chế độ, tổng cộng 1.083.600 sự kiện và không sai câu nào trong tập mẫu. Đo lời gọi xử lý sự kiện đã tạo sẵn, gồm tra cứu thiết lập và ứng dụng nhận chữ giả lập trong cùng tiến trình. Giao tiếp giữa các tiến trình, thời gian ứng dụng hiển thị chữ và xử lý bàn phím vật lý nằm ngoài phép đo.

### Kết quả trước đây

Ở **v0.4.0**, đã thử trên Apple Silicon với TextEdit (câu song ngữ, email, Shift + Space, Esc), Chrome (ô văn bản và vùng soạn thảo định dạng), VS Code (tên biến, từ khoá và chú thích) và Studio (Telex, VNI và từ điển cá nhân). Lúc đầu TextEdit và VS Code hiển thị phím gốc trong lượt nhập tự động. Lượt thử sau khi đặt lại tiêu điểm cho kết quả đúng.

Bản 0.2.0 xử lý từng phím mới dựa trên phần từ đã gõ. Ví dụ, cả `ruouwj` và `ruou75` đều cho **rượu** khi phím dấu móc đến sau cả cụm nguyên âm.

| Ứng dụng | Kết quả trên Apple Silicon |
| --- | --- |
| Chrome 159 | Đúng câu mẫu Telex và VNI trong ô văn bản. Đã thử Delete, Esc và dấu câu trong vùng soạn thảo định dạng. |
| VS Code 1.142 | Sau khi mở lại, cả hai kiểu gõ cho tệp UTF-8 khớp từng ký tự, kể cả xuống dòng và sửa dấu. |
| Word 16.115.3 | Đúng câu mẫu Telex và VNI trong ô Search. Word ở chế độ chỉ xem nên chưa xác minh phần thân tài liệu. |

Mỗi lượt gõ liên tục 162 phím, tương ứng ba lần câu “đường phố cứu lưu hươu rượu tiếng việt”. Lần đầu sau khi thêm nguồn nhập, VS Code và Word vẫn hiện phím gốc. Kết quả trên ghi nhận sau khi mở lại VS Code và lấy lại tiêu điểm trong Word. Các lượt này chưa bao phủ mọi trình soạn thảo hoặc máy Intel.
