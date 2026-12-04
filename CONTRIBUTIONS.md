# Phân công

## Project 1: Tích vô hướng của hai vector
- **TV1 ([Hoàng Vũ Tùng]):** Thuật toán tuần tự, sinh dữ liệu
- **TV2 ([Trần Quang Hiển]):** Thuật toán song song và thiết kế PCAM
- **TV3 ([Nguyễn Thiện Nhân]):** Lập trình bộ kiểm thử

## Project 2: Sàng số nguyên tố phân đoạn
- **TV1 ([Hoàng Vũ Tùng]):** Sàng phân đoạn song song
- **TV2 ([Trần Quang Hiển]):** Sàng cơ cơ, kiểm thử
- **TV3 ([Nguyễn Thiện Nhân]):** Sàng phân đoạn tuần tự và segment/cache

# Báo cáo đóng góp của các thành viên

## Project 1
- **TV3 (Nguyễn Thiện Nhân):** Phụ trách bộ kiểm thử tính đúng gồm 7 ca và 16 phép đối chiếu cho `dot_seq` và `dot_omp`. Bàn giao mã test, script chạy PowerShell và hướng dẫn tái lập trong README. Đã xác minh lượt chính thức đạt 16/16 và lượt sai đáp án trả mã lỗi. Ghi nhận hỗ trợ của Codex trong `AI_USAGE.md` (mục 2).
- **TV3 (Nguyễn Thiện Nhân) – Benchmark:** Trực tiếp biên dịch, sinh dữ liệu, chạy thử và đối chiếu hai phiên bản. Thực hành tách đầu ra PowerShell, chạy các cấu hình trên máy đo và xác nhận 60 lượt cho 12 cấu hình ban đầu. Chạy tổng hợp, kiểm tra bảng kết quả và lưu hai CSV trong `project1_vector_dot/results/`. Mở rộng khảo sát lên 5 kích thước với 100 lượt, bổ sung biểu đồ cột và trình bày riêng phép thử 100 triệu phần tử. Tiếp nhận mã script và hướng dẫn do Codex hỗ trợ, ghi chi tiết trong `AI_USAGE.md` (mục 3).

## Project 2

- **TV3 (Nguyễn Thiện Nhân):** Cập nhật phần sàng phân đoạn tuần tự để tái sử dụng sàng basic của TV2. Thống nhất danh sách nguyên tố dùng vector<int>, mảng đánh dấu dùng vector<char>, giữ const vector<int>& cho dữ liệu cơ sở và dùng long long ở các phép tính trung gian có thể tràn int. Chương trình main nhận tham số và in số lượng nguyên tố. Đã chạy kiểm tra tính đúng; khảo sát hiệu năng và segment/cache sẽ cập nhật riêng.
