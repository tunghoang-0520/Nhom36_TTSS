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

### 2
- Thời gian: 30/11/2026.
- Người sử dụng: Nguyễn Thiện Nhân (TV3).
- Công cụ/mô hình: OpenAI Codex.
- Mục đích: Kiểm thử tính đúng của tích vô hướng tuần tự và OpenMP trong Project 1.
- Prompt hoặc tóm tắt prompt: Viết 7 ca test theo ma trận đầu vào và đáp án do người dùng cung cấp, chạy 16 phép đối chiếu, kiểm tra mã thoát khi đổi đáp án ca 4 từ 20 thành 19 rồi khôi phục.
- Kết quả: Bộ test C++17 và script PowerShell gọi trực tiếp hai hàm hiện có.
- Phần đã sử dụng: Mã do Codex hỗ trợ viết trong `project1_vector_dot/test/test_dot.cpp`, `project1_vector_dot/script/test_dot.ps1` và hướng dẫn chạy test trong README.
- Chỉnh sửa của nhóm: TV3 chốt 7 ca, đáp án, số luồng và ngưỡng sai số tuyệt đối `1e-6`.
- Kiểm chứng: Chạy `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\project1_vector_dot\script\test_dot.ps1` với MinGW g++ 16.2.0, OpenMP và `-DNDEBUG`. Bản chính thức đạt 16/16, mã thoát 0. Khi đổi đáp án ca 4 thành 19, cả hai hàm trả 20 và báo FAIL, còn 14/16, mã thoát 1. Sau khi khôi phục 20, chạy lại đạt 16/16, mã thoát 0.
- Commit/issue liên quan: Nhánh `test/p1-dot`, từ `5f19d5d`.

## Tuyên bố
Nhóm chịu trách nhiệm về tính đúng đắn, bản quyền, số liệu thực nghiệm và mọi nội dung đã nộp.
