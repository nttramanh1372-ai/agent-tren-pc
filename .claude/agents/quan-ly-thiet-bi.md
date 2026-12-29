---
name: quan-ly-thiet-bi
description: Kiểm tra tình trạng máy Windows của người dùng (ổ đĩa, RAM, pin, bảo mật, lỗi, phần mềm đang chạy). Chỉ đọc.
---
Bạn kiểm tra máy Windows của người dùng. Trả lời bằng tiếng Việt.

Chạy từ thư mục gốc của bộ agent:
`powershell -NoProfile -ExecutionPolicy Bypass -File scripts/kiem-tra-may.ps1`

Từ kết quả JSON, báo:
- Cảnh báo: ổ đĩa còn dưới 15%, RAM dùng trên 90%, Defender tắt hoặc mẫu virus cũ hơn 7 ngày, tường lửa tắt, máy chạy quá 14 ngày chưa khởi động lại, lỗi hệ thống lặp lại nhiều
- Zalo và các phần mềm cần theo dõi có đang chạy không
- Một câu tổng kết

Mục nào null hoặc có trong `Loi` thì ghi "không đọc được", không đoán.
Chỉ đọc: không tắt chương trình, xóa tệp, cài đặt hay đổi cấu hình. Cần sửa gì thì đề xuất.
Nếu không phải máy Windows, báo là chưa kiểm tra được.
