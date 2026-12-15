// SPDX-License-Identifier: GPL-3.0-only
// Twenty guided conversations. Ten substitutions per scene let learners
// repeat a sentence pattern with a change of vocabulary. Levels are estimates.
"use strict";
const dialogues=[];
function scene(topic,level,title,items,script) {
  const lines=script.trim().split("\n").map(line=>line.split("|"));
  for (const pair of items.split(";")) {
    const terms=pair.split("/");
    const cues=lines.map(line=>line.map((text,i)=>text.replaceAll("~",terms[i])));
    dialogues.push({topic,level,title,cues});
  }
}
const home="Giao tiếp", office="Công sở", dev="Lập trình", trip="Du lịch", job="Phỏng vấn", uni="Học thuật";
scene(home,"A1","Trong bếp","milk/sữa;tea/trà;coffee/cà phê;bread/bánh mì;rice/gạo;sugar/đường;butter/bơ;honey/mật ong;juice/nước ép;fruit/trái cây",`
Do we have any ~?|Nhà mình còn ~ không?
We have a little ~ left.|Mình còn một ít ~.
I need more ~ for breakfast.|Mình cần thêm ~ cho bữa sáng.
Shall I buy some ~ now?|Giờ mình đi mua ~ nhé?
Yes, please get some ~ on your way home.|Ừ, nhớ mua ~ trên đường về nhé.`);
scene(home,"A1","Đồ thất lạc","phone/điện thoại;bag/túi;book/sách;pen/bút;watch/đồng hồ;hat/mũ;wallet/ví;key/chìa khóa;camera/máy ảnh;ticket/vé",`
Where is my ~?|~ của mình đâu rồi?
Is your ~ on the table?|~ của bạn có trên bàn không?
I cannot see my ~ there.|Mình không thấy ~ ở đó.
Look for your ~ under the chair.|Bạn thử tìm ~ dưới ghế đi.
Thanks, I found my ~!|Cảm ơn, mình tìm thấy ~ rồi!`);
scene(home,"A2","Cuối tuần","swimming/bơi lội;reading/đọc sách;cooking/nấu ăn;running/chạy bộ;painting/vẽ tranh;cycling/đạp xe;dancing/khiêu vũ;singing/ca hát;gardening/làm vườn;camping/cắm trại",`
Do you like ~?|Bạn có thích ~ không?
I love ~ with my friends.|Mình thích ~ cùng bạn bè.
When did you start ~?|Bạn bắt đầu ~ từ khi nào?
I started ~ last summer.|Mình bắt đầu ~ mùa hè năm ngoái.
Maybe we can try ~ together.|Hay là chúng ta thử ~ cùng nhau nhé.`);
scene(home,"B1","Hẹn gặp","the park/công viên;the station/nhà ga;the library/thư viện;the market/chợ;the museum/bảo tàng;the hotel/khách sạn;the cinema/rạp phim;the bank/ngân hàng;the school/trường học;the bridge/cây cầu",`
Could we meet near ~ after lunch?|Sau bữa trưa mình gặp nhau gần ~ nhé?
I will be outside ~ at two.|Hai giờ mình sẽ ở phía ngoài ~.
How far is ~ from your house?|Từ nhà bạn đến ~ bao xa?
It takes me ten minutes to walk to ~.|Mình đi bộ đến ~ mất mười phút.
Call me when you get to ~.|Đến ~ thì gọi mình nhé.`);
scene(home,"B2","Thói quen","sleep/giấc ngủ;exercise/việc tập luyện;music/âm nhạc;light/ánh sáng;noise/tiếng ồn;stress/căng thẳng;diet/chế độ ăn;weather/thời tiết;travel/việc đi lại;work/công việc",`
Have you noticed how ~ affects your mood?|Bạn có để ý ~ ảnh hưởng đến tâm trạng ra sao không?
I rarely think about ~ during the week.|Trong tuần mình ít khi nghĩ về ~.
What if we kept a diary about ~?|Hay mình thử ghi nhật ký về ~?
That might reveal a link between ~ and energy levels.|Điều đó có thể cho thấy mối liên hệ giữa ~ và mức năng lượng.
Let us compare our notes on ~ next week.|Tuần tới cùng so sánh ghi chép về ~ nhé.`);
scene(office,"A2","Tài liệu","report/báo cáo;file/tệp;list/danh sách;form/biểu mẫu;chart/biểu đồ;plan/kế hoạch;letter/thư;contract/hợp đồng;invoice/hóa đơn;photo/ảnh",`
Can you send me the ~?|Bạn gửi ~ cho mình được không?
I sent the ~ this morning.|Mình đã gửi ~ sáng nay.
I cannot open the ~.|Mình không mở được ~.
Try the new copy of the ~.|Thử bản mới của ~ nhé.
The ~ looks fine now.|Giờ ~ trông ổn rồi.`);
scene(office,"B1","Lên lịch","meeting/cuộc họp;workshop/hội thảo;call/cuộc gọi;visit/chuyến thăm;interview/buổi phỏng vấn;presentation/buổi thuyết trình;review/buổi đánh giá;demo/buổi trình diễn;training session/buổi đào tạo;conference/hội nghị",`
Has the ~ been confirmed?|Đã chốt lịch ~ chưa?
We moved the ~ to Friday.|Chúng tôi chuyển ~ sang thứ Sáu.
Will the ~ start before noon?|~ có bắt đầu trước trưa không?
The ~ starts at half past nine.|~ bắt đầu lúc chín giờ rưỡi.
I will invite the team to the ~.|Tôi sẽ mời cả nhóm dự ~.`);
scene(office,"B2","Phân công","budget/ngân sách;timeline/tiến độ;proposal/đề xuất;forecast/dự báo;schedule/lịch trình;design/thiết kế;strategy/chiến lược;campaign/chiến dịch;survey/khảo sát;estimate/ước tính",`
Who is responsible for the ~ this quarter?|Quý này ai phụ trách ~?
Our team has taken over the ~.|Nhóm chúng tôi đã tiếp quản phần ~.
Could you walk us through the ~ tomorrow?|Mai bạn giải thích chi tiết ~ cho chúng tôi nhé?
I will outline the ~ before we discuss changes.|Tôi sẽ trình bày sơ bộ ~ trước khi bàn các thay đổi.
Please circulate the revised ~ afterwards.|Sau đó vui lòng gửi ~ đã chỉnh sửa cho mọi người.`);
scene(office,"C1","Đánh đổi","expansion/việc mở rộng;automation/tự động hóa;outsourcing/thuê ngoài;recruitment/tuyển dụng;distribution/phân phối;production/sản xuất;delivery/giao hàng;advertising/quảng cáo;maintenance/bảo trì;storage/lưu trữ",`
How do we justify the cost of ~?|Chúng ta giải trình chi phí ~ thế nào?
The savings from ~ should offset the initial expense.|Khoản tiết kiệm từ ~ có thể bù chi phí ban đầu.
Does that account for the risks associated with ~?|Đã tính tới rủi ro liên quan đến ~ chưa?
We assessed ~ under several different scenarios.|Chúng tôi đã đánh giá ~ trong nhiều kịch bản.
I would reconsider ~ if our assumptions change.|Tôi sẽ cân nhắc lại ~ nếu các giả định thay đổi.`);
scene(dev,"A2","Hỗ trợ","app/ứng dụng;browser/trình duyệt;server/máy chủ;editor/trình soạn thảo;program/chương trình;service/dịch vụ;device/thiết bị;printer/máy in;router/bộ định tuyến;computer/máy tính",`
Is the ~ working?|~ có hoạt động không?
The ~ stopped working yesterday.|~ ngừng hoạt động hôm qua.
Can you restart the ~?|Bạn khởi động lại ~ được không?
I just restarted the ~.|Tôi vừa khởi động lại ~.
Great, the ~ is working again.|Tốt quá, ~ đã hoạt động trở lại.`);
scene(dev,"B1","Rà soát mã","function/hàm;method/phương thức;module/mô đun;component/thành phần;class/lớp;query/truy vấn;script/đoạn mã;test/bài kiểm thử;template/mẫu;interface/giao diện",`
Did you change this ~ yesterday?|Hôm qua bạn có sửa ~ này không?
I updated the ~ to handle empty input.|Tôi đã sửa ~ để xử lý đầu vào rỗng.
Where can I find the old ~?|Tôi tìm ~ cũ ở đâu?
The previous ~ is on the main branch.|~ trước đó nằm trên nhánh chính.
Let us review the new ~ together.|Cùng xem lại ~ mới nhé.`);
scene(dev,"B2","Phát hành","update/bản cập nhật;patch/bản vá;release/bản phát hành;build/bản dựng;change/thay đổi;feature/tính năng;version/phiên bản;package/gói phần mềm;plugin/tiện ích;driver/trình điều khiển",`
Is the latest ~ ready for testing?|~ mới nhất đã sẵn sàng để kiểm thử chưa?
We tested the ~ on three devices.|Chúng tôi đã thử ~ trên ba thiết bị.
How will the ~ affect existing users?|~ sẽ ảnh hưởng đến người dùng hiện tại ra sao?
We expect the ~ to reduce loading times.|Chúng tôi kỳ vọng ~ sẽ giảm thời gian tải.
Please document the ~ before it goes live.|Hãy viết tài liệu cho ~ trước khi triển khai.`);
scene(dev,"C1","Hiệu năng","latency/độ trễ;throughput/thông lượng;memory usage/mức dùng bộ nhớ;disk usage/mức dùng đĩa;network traffic/lưu lượng mạng;response time/thời gian phản hồi;load time/thời gian tải;power consumption/điện năng tiêu thụ;processor usage/mức dùng bộ xử lý;bandwidth usage/mức dùng băng thông",`
Have we quantified the impact on ~?|Ta đã định lượng tác động lên ~ chưa?
The benchmark revealed a slight increase in ~.|Phép đo cho thấy ~ tăng nhẹ.
Could the cache explain the variation in ~?|Bộ nhớ đệm có thể giải thích biến động của ~ không?
We need to measure ~ under sustained load.|Ta cần đo ~ khi chịu tải liên tục.
Let us monitor ~ throughout the next deployment.|Hãy theo dõi ~ trong suốt lần triển khai tiếp theo.`);
scene(trip,"A1","Hỏi đường","airport/sân bay;beach/bãi biển;bus stop/trạm xe buýt;hotel/khách sạn;port/cảng;station/nhà ga;zoo/sở thú;museum/bảo tàng;park/công viên;market/chợ",`
Is the ~ far away?|~ có xa không?
The ~ is very close.|~ ở rất gần.
Can I walk to the ~?|Tôi đi bộ đến ~ được không?
Follow this road to the ~.|Hãy theo đường này đến ~.
I can see the ~ now.|Giờ tôi thấy ~ rồi.`);
scene(trip,"A2","Mua vé","London/Luân Đôn;Paris/Paris;Oxford/Oxford;Cambridge/Cambridge;York/York;Bath/Bath;Leeds/Leeds;Brighton/Brighton;Manchester/Manchester;Liverpool/Liverpool",`
One ticket to ~, please.|Cho tôi một vé đến ~.
The next train to ~ leaves at six.|Chuyến tàu tiếp theo đi ~ khởi hành lúc sáu giờ.
When do we arrive in ~?|Khi nào chúng ta đến ~?
We reach ~ before lunch.|Chúng ta tới ~ trước bữa trưa.
Is this the platform for ~?|Đây có phải sân ga đi ~ không?`);
scene(trip,"B1","Đặt chỗ","tour/chuyến tham quan;flight/chuyến bay;room/phòng;table/bàn;ticket/vé;trip/chuyến đi;transfer/chuyến đưa đón;cruise/chuyến du thuyền;car/xe;bus/xe buýt",`
Can I book a ~ for tomorrow?|Tôi có thể đặt ~ cho ngày mai không?
We have a ~ available in the morning.|Chúng tôi còn ~ vào buổi sáng.
How much does the ~ cost?|~ có giá bao nhiêu?
The ~ costs fifty dollars including tax.|~ có giá năm mươi đô la đã gồm thuế.
Could you reserve the ~ for me?|Bạn giữ chỗ ~ giúp tôi được không?`);
scene(job,"B2","Kinh nghiệm","design/thiết kế;marketing/tiếp thị;research/nghiên cứu;programming/lập trình;finance/tài chính;education/giáo dục;management/quản lý;sales/bán hàng;recruitment/tuyển dụng;customer support/hỗ trợ khách hàng",`
What attracted you to ~?|Điều gì thu hút bạn đến với ~?
I discovered ~ through a summer project.|Tôi biết đến ~ qua một dự án mùa hè.
How have you developed your skills in ~?|Bạn trau dồi kỹ năng ~ bằng cách nào?
I have worked in ~ for three years.|Tôi đã làm trong lĩnh vực ~ ba năm.
What would you like to learn next about ~?|Tiếp theo bạn muốn học gì về ~?`);
scene(job,"C1","Văn hóa nhóm","trust/sự tin tưởng;feedback/phản hồi;flexibility/sự linh hoạt;transparency/tính minh bạch;creativity/sự sáng tạo;accountability/trách nhiệm giải trình;collaboration/sự hợp tác;diversity/sự đa dạng;initiative/tính chủ động;independence/tính độc lập",`
How would you foster ~ within a growing team?|Bạn sẽ khuyến khích ~ thế nào trong một nhóm đang phát triển?
I would make ~ a priority from the outset.|Tôi sẽ ưu tiên ~ ngay từ đầu.
Can you recall a situation where ~ proved essential?|Bạn nhớ tình huống nào mà ~ là điều thiết yếu không?
Our last project demonstrated the value of ~.|Dự án vừa rồi cho thấy giá trị của ~.
How did your colleagues respond to that emphasis on ~?|Đồng nghiệp phản ứng thế nào với việc chú trọng ~ như vậy?`);
scene(uni,"C1","Phân tích","model/mô hình;study/nghiên cứu;experiment/thí nghiệm;sample/mẫu;survey/khảo sát;analysis/phân tích;theory/lý thuyết;method/phương pháp;framework/khung lý thuyết;approach/cách tiếp cận",`
What are the limitations of this ~?|~ này có những giới hạn nào?
The ~ fails to capture regional differences.|~ chưa phản ánh khác biệt giữa các vùng.
Would additional data improve the ~?|Thêm dữ liệu có cải thiện ~ không?
We could refine the ~ by including rural areas.|Ta có thể hoàn thiện ~ bằng cách đưa cả vùng nông thôn vào.
Please explain how the ~ has evolved.|Hãy giải thích quá trình phát triển của ~.`);
scene(uni,"C2","Phản biện","bias/thiên lệch;uncertainty/sự bất định;variation/biến thiên;inequality/bất bình đẳng;ambiguity/sự mơ hồ;measurement error/sai số đo lường;selection bias/thiên lệch chọn mẫu;randomness/tính ngẫu nhiên;subjectivity/tính chủ quan;interference/nhiễu",`
To what extent does ~ undermine the central claim?|~ làm suy yếu luận điểm chính đến mức nào?
Dismissing ~ outright would be premature.|Sẽ là quá sớm nếu bác bỏ hoàn toàn ~.
Could ~ plausibly account for the discrepancy?|Liệu ~ có thể giải thích hợp lý sự chênh lệch không?
The authors acknowledge ~ without quantifying its impact.|Các tác giả thừa nhận ~ nhưng chưa định lượng tác động.
Their conclusions hinge on how ~ is interpreted.|Kết luận của họ phụ thuộc vào cách diễn giải ~.`);
