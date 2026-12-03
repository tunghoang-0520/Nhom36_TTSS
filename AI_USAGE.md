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

### 3
- Thời gian: 30/11/2026.
- Người sử dụng: Nguyễn Thiện Nhân (TV3).
- Công cụ/mô hình: OpenAI Codex.
- Mục đích: Học quy trình benchmark tích vô hướng và tự chạy thí nghiệm trên máy đo.
- Prompt hoặc tóm tắt prompt: Hướng dẫn từng bước cách chạy chương trình tuần tự/OpenMP, tách kết quả PowerShell, ghi CSV, mở rộng từ một kích thước lên ba kích thước và tính median, min–max, speedup, efficiency. Hỗ trợ ghi lại cách đo và đóng góp của TV3.
- Phần TV3 trực tiếp thực hiện: Biên dịch ba chương trình C++, sinh dữ liệu và chạy thử hai phiên bản trên cùng đầu vào trong VS Code. Tự áp dụng mẫu lọc `time_ms` để lấy và chuyển `io_ms` thành số. Tạo file script và thực hành ghép kết quả tuần tự/OpenMP thành CSV thử theo hướng dẫn. Chạy các bản script trên máy đo, kiểm tra số lượt 10, 20 và 60 qua Terminal, chạy script tổng hợp, xem bảng 12 cấu hình và lưu hai CSV vào `results/`.
- Phần AI hỗ trợ và đã sử dụng: Đưa mẫu PowerShell đơn giản để gọi chương trình, đọc đầu ra và tạo dòng CSV. Cung cấp các bản mã mở rộng cho `benchmark_dot.ps1` và mã `summarize_dot.ps1`, gồm ma trận kích thước/luồng, vòng lặp, thiết lập PATH MinGW, kiểm tra mã thoát và sai số, ghi CSV, nhóm dữ liệu và tính thống kê. Hướng dẫn tạo thư mục `results/` và sao chép các CSV, rồi hỗ trợ rà soát số liệu và soạn ghi chú đo, README và mục đóng góp.
- Kết quả: Hai script PowerShell, một CSV gốc 60 lượt, một CSV tóm tắt 12 cấu hình và tài liệu tái lập. Các số đo do chương trình chạy trên máy của TV3.
- Kiểm chứng: TV3 chạy hai bản trên cùng file thử, thấy kết quả tích vô hướng khớp, rồi xác nhận mỗi cấu hình có 5 lượt trong CSV cuối. Codex đối chiếu hai file trong `results/` với bản sinh trong `build/`, kiểm tra đủ 60 kết quả trong sai số `1e-6` và tính lại min, median, max, speedup, efficiency cho bảng 12 dòng từ CSV gốc.
- Commit/issue liên quan: Nhánh `feat/p1-dot-benchmark`, mốc mã nguồn `1e06454`.

### 4
- Thời gian: 03/12/2026.
- Người sử dụng: Nguyễn Thiện Nhân (TV3).
- Công cụ: OpenAI Codex.
- Mục đích: Khảo sát ảnh hưởng của kích thước đoạn đến thời gian chạy sàng phân đoạn tuần tự trong Project 2.
- Phần AI hỗ trợ: Giải thích quan hệ giữa kích thước đoạn và bộ nhớ cache, viết script PowerShell để đo thời gian toàn chương trình, kiểm tra kết quả đếm, lưu CSV và hướng dẫn so sánh trung vị.
- Phần TV3 thực hiện: Chạy chương trình trên máy AMD Ryzen 7 170 với đoạn 16, 32 và 64 KiB, thu số liệu cho hai giá trị N và kiểm tra số lượt của từng cấu hình.
- Kết quả và kiểm chứng: CSV có 30 lượt đo, mỗi cấu hình có 5 lượt. Chương trình đếm được 664.579 số nguyên tố đến 10 triệu và 5.761.455 số nguyên tố đến 100 triệu. Đoạn 32 KiB có trung vị thấp nhất trong ba mức ở cả hai quy mô. Thí nghiệm đo thời gian toàn tiến trình và không thu thập số lần trượt cache.
- Nhánh liên quan: `feat/p2-segment-benchmark`.

## Tuyên bố
Nhóm chịu trách nhiệm về tính đúng đắn, bản quyền, số liệu thực nghiệm và mọi nội dung đã nộp.
