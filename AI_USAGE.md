## Lịch sử

### 1
- Thời gian: 23/11/2026 (cập nhật 26/11/2026)
- Người sử dụng: Hoàng Vũ Tùng (TV1)
- Công cụ/mô hình: Antigravity
- Mục đích: Tạo chương trình sinh dữ liệu hai vector `double` với `N` và `seed` cố định cho Project 1.
- Prompt hoặc tóm tắt prompt: Tạo file `sinh_dl.cpp` sinh dữ liệu với `N` và `seed` cố định; chuẩn hóa kiểm tra tham số và code convention theo `dot_omp.cpp`.
- Kết quả: File `project1_vector_dot/src/sinh_dl.cpp` sinh hai vector `double` phân phối đều trong `[-10.0, 10.0]` bằng `std::mt19937_64` và ghi ra file text (dòng 1 là `N`, dòng 2 là vector `a`, dòng 3 là vector `b`).
- Phần đã sử dụng: Khung xử lý tham số CLI, sinh số ngẫu nhiên theo `seed` và ghi dữ liệu ra file trong `project1_vector_dot/src/sinh_dl.cpp`.
- Chỉnh sửa của nhóm: Nâng độ chính xác ghi số thực từ 15 lên 17 chữ số (`std::setprecision(17)`), bổ sung kiểm tra chặt tham số đầu vào (chặn `N <= 0`, `seed` âm, ký tự thừa) và chuẩn hóa phong cách code đồng nhất với `dot_omp.cpp`.
- Kiểm chứng: Biên dịch với `g++ -O3 -std=c++17 -Wall -Wextra` không lỗi, không cảnh báo; chạy thử sinh dữ liệu với `N = 100,000` và `N = 1,000,000` (`seed = 42`), đối chiếu đọc lại bằng `seq_dot` và `par_dot` (sai số `<= 10^-9`, đạt ngưỡng `< 10^-6`), đồng thời kiểm thử các trường hợp lỗi đầu vào (`N = -5`, `seed = -1`, thiếu tham số).
- Commit/issue liên quan: Nhánh `feat/p1-dot-seq` (cập nhật mã commit sau khi commit/PR).

## Tuyên bố
Nhóm chịu trách nhiệm về tính đúng đắn, bản quyền, số liệu thực nghiệm và mọi nội dung đã nộp.
