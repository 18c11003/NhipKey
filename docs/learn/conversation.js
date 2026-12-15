// SPDX-License-Identifier: GPL-3.0-only
"use strict";
// Each dialogue alternates A and B. The same situation is revisited with
// different vocabulary, both for role play and for progressive typing drills.
scene(dev,"B1","Daily stand-up","login page/trang đăng nhập;search bar/thanh tìm kiếm;dashboard/bảng tổng quan;mobile app/ứng dụng di động;checkout page/trang thanh toán;help panel/bảng trợ giúp;calendar/lịch;profile page/trang cá nhân;editor/trình soạn thảo;menu/trình đơn;shopping cart/giỏ hàng;file picker/hộp chọn tệp;toolbar/thanh công cụ;settings screen/màn hình cài đặt;report/báo cáo;preview/bản xem trước;data table/bảng dữ liệu;landing page/trang giới thiệu;map/bản đồ;contact form/biểu mẫu liên hệ",`
How is the ~ coming along?|Phần ~ tiến triển thế nào?
I finished the first draft of the ~.|Tôi đã làm xong bản đầu của ~.
Can we see the ~ today?|Hôm nay xem ~ được không?
I can show the ~ after lunch.|Sau bữa trưa tôi có thể trình bày ~.
Does the ~ work on smaller screens?|~ chạy được trên màn hình nhỏ không?
I tested the ~ on my phone.|Tôi đã thử ~ trên điện thoại.
Do you need help with the ~?|Bạn cần hỗ trợ về ~ không?
Could you review the ~ for me?|Bạn xem lại ~ giúp tôi nhé?
I will check the ~ before our call.|Tôi sẽ kiểm tra ~ trước cuộc gọi.
Thanks, I will share a link to the ~.|Cảm ơn, tôi sẽ gửi liên kết đến ~.`);
scene(dev,"B2","Điều tra lỗi","timeout/lỗi hết thời gian;delay/độ trễ;crash/sự cố ứng dụng;error/lỗi;warning/cảnh báo;failure/sự cố;slowdown/tình trạng chậm;memory leak/rò rỉ bộ nhớ;display issue/lỗi hiển thị;sync issue/lỗi đồng bộ;formatting issue/lỗi định dạng;glitch/trục trặc;flicker/hiện tượng nhấp nháy;connection issue/lỗi kết nối;layout issue/lỗi bố cục;hang/hiện tượng treo;audio issue/lỗi âm thanh;freeze/hiện tượng đứng hình;rendering issue/lỗi kết xuất;startup issue/lỗi khởi động",`
When did you first notice the ~?|Bạn thấy ~ lần đầu khi nào?
I noticed the ~ after the update.|Tôi nhận thấy ~ sau khi cập nhật.
Can you reproduce the ~ locally?|Bạn có tái hiện ~ trên máy mình được không?
The ~ occurs when I open two tabs.|~ xảy ra khi tôi mở hai thẻ.
Could you record the ~ on video?|Bạn quay video ~ được không?
I have already attached a clip of the ~.|Tôi đã đính kèm đoạn phim về ~.
Have we isolated the cause of the ~?|Chúng ta xác định được nguyên nhân ~ chưa?
The ~ seems related to a recent change.|~ có vẻ liên quan đến một thay đổi gần đây.
Let us write a test for the ~.|Cùng viết bài kiểm thử cho ~ nhé.
I will track the ~ in a separate ticket.|Tôi sẽ theo dõi ~ trong một phiếu riêng.`);
scene(dev,"C1","System design","queue/hàng đợi;cache/bộ nhớ đệm;database/cơ sở dữ liệu;gateway/cổng kết nối;scheduler/bộ lập lịch;worker/tiến trình xử lý;proxy/máy chủ trung gian;index/chỉ mục;pipeline/chuỗi xử lý;message broker/trình chuyển tin;storage layer/tầng lưu trữ;search engine/công cụ tìm kiếm;parser/bộ phân tích;load balancer/bộ cân bằng tải;event stream/luồng sự kiện;processing layer/tầng xử lý;service/dịch vụ;cluster/cụm máy chủ;data store/kho dữ liệu;delivery network/mạng phân phối",`
Why introduce a separate ~?|Vì sao cần một ~ riêng?
A dedicated ~ would simplify the design.|Một ~ chuyên dụng sẽ đơn giản hóa thiết kế.
How would the ~ handle peak demand?|~ sẽ xử lý tải cao điểm thế nào?
We could scale the ~ independently.|Ta có thể mở rộng ~ độc lập.
What happens if the ~ becomes unavailable?|Chuyện gì xảy ra khi ~ không khả dụng?
We can temporarily bypass the ~.|Ta có thể tạm thời bỏ qua ~.
Would the ~ require additional monitoring?|~ có cần giám sát thêm không?
We would measure the impact of the ~ on latency.|Ta sẽ đo ảnh hưởng của ~ đến độ trễ.
How would you validate the ~ under load?|Bạn sẽ kiểm chứng ~ khi chịu tải ra sao?
I would benchmark the ~ against our current setup.|Tôi sẽ đo và so sánh ~ với cấu hình hiện tại.`);
scene(job,"B2","Technical interview","testing/kiểm thử;debugging/gỡ lỗi;documentation/viết tài liệu;automation/tự động hóa;refactoring/tái cấu trúc;architecture/kiến trúc;deployment/triển khai;mentoring/hướng dẫn;prototyping/làm mẫu;estimation/ước lượng;design/thiết kế;analysis/phân tích;maintenance/bảo trì;planning/lập kế hoạch;monitoring/giám sát;integration/tích hợp;optimization/tối ưu;research/nghiên cứu;communication/giao tiếp;accessibility/khả năng tiếp cận",`
Can you describe your experience with ~?|Bạn mô tả kinh nghiệm về ~ được không?
I worked on ~ at a small company.|Tôi từng phụ trách ~ tại một công ty nhỏ.
How did your team approach ~?|Nhóm của bạn tiếp cận ~ ra sao?
We set aside time for ~ every week.|Tuần nào chúng tôi cũng dành thời gian cho ~.
What was the biggest challenge with ~?|Thách thức lớn nhất về ~ là gì?
It was hard to balance ~ with other priorities.|Khó cân đối ~ với các ưu tiên khác.
How did you make ~ more effective?|Bạn đã làm gì để ~ hiệu quả hơn?
I introduced a checklist for ~.|Tôi đưa vào danh sách kiểm tra cho ~.
What would you change about ~ next time?|Lần sau bạn muốn thay đổi gì về ~?
I would involve more colleagues in ~.|Tôi sẽ mời thêm đồng nghiệp tham gia ~.`);
scene(office,"B1","Báo cáo tuần","project/dự án;plan/kế hoạch;report/báo cáo;proposal/đề xuất;budget/ngân sách;strategy/chiến lược;estimate/dự toán;timeline/lịch trình;presentation/bài thuyết trình;survey/khảo sát;contract/hợp đồng;forecast/dự báo;summary/bản tóm tắt;document/tài liệu;guide/hướng dẫn;brochure/tờ giới thiệu;chart/biểu đồ;draft/bản thảo;sample/mẫu;design/thiết kế",`
Do you have an update on the ~?|Bạn có tin mới về ~ không?
We made progress on the ~ this week.|Tuần này chúng tôi có tiến triển về ~.
Has the client seen the ~ yet?|Khách hàng đã xem ~ chưa?
They received the ~ on Monday.|Họ nhận ~ hôm thứ Hai.
Did they have questions about the ~?|Họ có hỏi gì về ~ không?
They asked us to simplify the ~.|Họ yêu cầu đơn giản hóa ~.
Can we revise the ~ by Friday?|Ta sửa ~ trước thứ Sáu được không?
I need another day to finish the ~.|Tôi cần thêm một ngày để hoàn tất ~.
Please send me the ~ when it is ready.|Khi xong hãy gửi ~ cho tôi.
I will email the ~ tomorrow afternoon.|Chiều mai tôi sẽ gửi ~ qua email.`);
scene(office,"B2","Làm việc từ xa","client/khách hàng;manager/quản lý;designer/nhà thiết kế;engineer/kỹ sư;analyst/chuyên viên phân tích;consultant/cố vấn;director/giám đốc;developer/lập trình viên;editor/biên tập viên;organizer/người tổ chức;trainer/giảng viên;writer/người viết;translator/biên dịch viên;coordinator/điều phối viên;supplier/nhà cung cấp;partner/đối tác;accountant/kế toán viên;recruiter/nhà tuyển dụng;reviewer/người đánh giá;presenter/người thuyết trình",`
Will the ~ join us remotely?|~ sẽ tham gia từ xa chứ?
The ~ is working from home today.|Hôm nay ~ làm việc tại nhà.
Has anyone sent the link to the ~?|Có ai gửi liên kết cho ~ chưa?
I invited the ~ earlier this morning.|Tôi đã mời ~ sáng nay.
What time zone is the ~ in?|~ đang ở múi giờ nào?
The ~ is two hours ahead of us.|Giờ của ~ sớm hơn chúng ta hai tiếng.
Should we wait for the ~ before starting?|Ta đợi ~ rồi bắt đầu nhé?
The ~ just asked us to go ahead.|~ vừa nhắn chúng ta cứ bắt đầu.
Could you take notes for the ~?|Bạn ghi chú cho ~ được không?
I will share the minutes with the ~ afterwards.|Sau đó tôi sẽ gửi biên bản cho ~.`);
scene(home,"A1","Màu sắc","shirt/áo sơ mi;hat/mũ;bag/túi;bike/xe đạp;cup/cốc;pen/bút;book/sách;phone/điện thoại;coat/áo khoác;dress/váy;box/hộp;chair/ghế;ball/quả bóng;car/ô tô;scarf/khăn quàng;watch/đồng hồ;lamp/đèn;boat/thuyền;kite/diều;toy/đồ chơi",`
Is this your ~?|Đây là ~ của bạn à?
No, my ~ is blue.|Không, ~ của mình màu xanh.
Is that blue ~ yours?|~ màu xanh kia của bạn à?
Yes, that is my ~.|Đúng, đó là ~ của mình.
I like your blue ~.|Mình thích ~ màu xanh của bạn.
My sister has a red ~.|Chị mình có ~ màu đỏ.
Does she like her ~?|Chị ấy thích ~ của mình không?
She loves her new ~.|Chị ấy rất thích ~ mới.
I want a green ~.|Mình muốn có ~ màu xanh lá.
We can look for a green ~ tomorrow.|Mai mình có thể đi tìm ~ màu xanh lá.`);
scene(home,"A2","Đi chợ","rice/gạo;bread/bánh mì;cheese/phô mai;milk/sữa;tea/trà;coffee/cà phê;juice/nước ép;water/nước;salt/muối;sugar/đường;butter/bơ;honey/mật ong;flour/bột mì;fruit/trái cây;fish/cá;chicken/thịt gà;soup/súp;chocolate/sô cô la;cream/kem;oil/dầu ăn",`
Where can I find some ~?|Tôi có thể tìm ~ ở đâu?
The ~ is over there.|~ ở đằng kia.
How much ~ do we need?|Chúng ta cần bao nhiêu ~?
We only need a little ~.|Chúng ta chỉ cần một ít ~.
Is this ~ from a local shop?|~ này mua ở cửa hàng gần đây à?
I bought the ~ at the market.|Tôi mua ~ ở chợ.
Was the ~ expensive?|~ có đắt không?
The ~ was cheaper than usual.|~ rẻ hơn mọi khi.
Please put the ~ in my bag.|Làm ơn cho ~ vào túi của tôi.
The ~ is in the kitchen now.|Giờ ~ ở trong bếp rồi.`);
scene(trip,"A2","Tham quan","museum/bảo tàng;library/thư viện;market/chợ;park/công viên;garden/vườn;castle/lâu đài;gallery/phòng tranh;palace/cung điện;zoo/sở thú;beach/bãi biển;harbor/bến cảng;lake/hồ;village/làng;island/đảo;temple/đền;church/nhà thờ;tower/tháp;bridge/cầu;theater/nhà hát;square/quảng trường",`
Shall we visit the ~ today?|Hôm nay mình đi thăm ~ nhé?
I went to the ~ last year.|Năm ngoái mình đã đến ~.
Did you enjoy the ~?|Bạn có thích ~ không?
The ~ was beautiful in spring.|Mùa xuân ~ rất đẹp.
How do we get to the ~?|Mình đến ~ bằng cách nào?
We can take a bus to the ~.|Mình có thể bắt xe buýt đến ~.
Is there a cafe near the ~?|Có quán cà phê gần ~ không?
There is a small cafe opposite the ~.|Có quán cà phê nhỏ đối diện ~.
Can we take pictures of the ~?|Mình chụp ảnh ~ được không?
I have a photo of the ~ on my phone.|Mình có ảnh ~ trong điện thoại.`);
scene(uni,"C1","Thảo luận nghiên cứu","model/mô hình;study/nghiên cứu;experiment/thí nghiệm;sample/mẫu;survey/khảo sát;analysis/phân tích;theory/lý thuyết;method/phương pháp;framework/khung lý thuyết;approach/cách tiếp cận;dataset/tập dữ liệu;paper/bài báo;proposal/đề xuất;assessment/đánh giá;review/tổng quan;simulation/mô phỏng;comparison/so sánh;report/báo cáo;project/dự án;investigation/cuộc điều tra",`
What motivated the original ~?|Đâu là động lực ban đầu cho ~?
The ~ grew out of a classroom discussion.|~ bắt nguồn từ cuộc thảo luận trên lớp.
How does the ~ relate to previous work?|~ liên quan thế nào đến các công trình trước?
The ~ builds on earlier findings.|~ kế thừa những phát hiện trước đây.
Did anyone challenge the assumptions behind the ~?|Có ai phản biện các giả định của ~ không?
Several readers questioned the scope of the ~.|Một số độc giả đặt câu hỏi về phạm vi ~.
How might we extend the ~ to other settings?|Làm sao mở rộng ~ sang bối cảnh khác?
We could adapt the ~ to different populations.|Ta có thể điều chỉnh ~ cho nhiều nhóm dân số.
Where can we read more about the ~?|Có thể tìm hiểu thêm về ~ ở đâu?
The authors describe the ~ in detail online.|Các tác giả mô tả chi tiết ~ trên mạng.`);
