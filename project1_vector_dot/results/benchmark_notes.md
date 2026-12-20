# Ghi chú benchmark Project 1

TV3 (Nguyễn Thiện Nhân) thực hiện đợt đo thống nhất ngày **20/12/2026** trên nền mã nguồn `9280a82`, mở rộng từ ma trận 4 cấu hình trước đó (30/11–03/12/2026) sang 5 cấu hình gồm tuần tự và OpenMP 1, 2, 4, 8 luồng yêu cầu.

## Môi trường đo

| Hạng mục | Cấu hình |
|---|---|
| CPU | AMD Ryzen 7 170 with Radeon Graphics, 8 lõi vật lý, 16 luồng logic |
| RAM khả dụng cho hệ điều hành | Khoảng 15,25 GiB |
| Hệ điều hành | Windows 11 26H2, build 26300 |
| Shell | Windows PowerShell 5.1 |
| Trình biên dịch | GCC 16.2.0, MinGW-w64 x86_64 UCRT POSIX SEH (WinLibs r3) |
| OpenMP | GNU libgomp (`libgomp-1.dll`), trình biên dịch công bố `_OPENMP=202111` |
| Cờ biên dịch | `-O3 -std=c++17 -Wall -Wextra` cho cả ba chương trình, thêm `-fopenmp` cho bản song song |

## Phương pháp đo

- Dùng năm kích thước 100.000, 500.000, 1.000.000, 2.000.000 và 5.000.000 phần tử trên mỗi vector. Với từng kích thước, sinh một file bằng seed 42 và dùng lại file đó cho cả năm cấu hình.
- Mỗi kích thước có 5 vòng đo. Trong mỗi vòng chạy theo thứ tự tuần tự, OpenMP 1 luồng, 2 luồng, 4 luồng và 8 luồng. Tổng cộng **125 lượt trên 25 cấu hình** trong cùng một đợt đo liên tục. Script không có lượt warm-up riêng.
- Mỗi lượt khởi chạy một tiến trình và đọc lại dữ liệu. `io_ms` gồm mở và đọc file văn bản, phân tích số và chuẩn bị hai vector. `time_ms` đo lời gọi hàm tính, bao gồm chi phí OpenMP phát sinh trong hàm. `total_ms` bao phủ hai giai đoạn trên và kết thúc trước khi in kết quả. Thời gian sinh dữ liệu được thực hiện trước các lượt đo.
- Script đối chiếu mỗi kết quả với lượt tuần tự đầu tiên của cùng kích thước, dùng sai số tuyệt đối tối đa `1e-6`. Toàn bộ 125 lượt đều đạt kiểm tra tính đúng.
- Tóm tắt min, median và max từ 5 giá trị `time_ms` của mỗi cấu hình. Speedup bằng median tuần tự chia cho median OpenMP cùng kích thước. Efficiency (%) bằng speedup chia cho số luồng OpenMP yêu cầu, nhân 100.

## Tệp kết quả

- [benchmark_raw.csv](benchmark_raw.csv) chứa 125 lượt đo với seed, phiên bản, số luồng, số thứ tự lượt, kết quả tích vô hướng và ba trường thời gian.
- [benchmark_summary.csv](benchmark_summary.csv) chứa 25 dòng thống kê, mỗi dòng tổng hợp 5 lượt.

## Nhận xét từ bộ số đo

| Số phần tử | Tuần tự (ms) | OMP 4 luồng (ms) | $S(4)$ | OMP 8 luồng (ms) | $S(8)$ | $E(8)$ (%) |
|---:|---:|---:|---:|---:|---:|---:|
| 100.000 | 0,129 | 1,710 | 0,075× | 1,936 | 0,067× | 0,83% |
| 500.000 | 0,683 | 2,022 | 0,338× | 2,583 | 0,264× | 3,31% |
| 1.000.000 | 1,491 | 2,202 | 0,677× | 2,437 | 0,612× | 7,65% |
| 2.000.000 | 3,181 | 2,817 | 1,129× | 2,828 | 1,125× | 14,06% |
| 5.000.000 | 7,704 | 5,322 | 1,448× | 4,722 | 1,632× | 20,39% |

- **Kích thước nhỏ ($N \le 1.000.000$):** OpenMP 2, 4 và 8 luồng đều chậm hơn bản tuần tự; mốc 8 luồng chậm hơn cả 4 luồng do chi phí tạo/đánh thức đội luồng và gộp `reduction` lớn hơn lợi ích chia nhỏ tính toán (thời gian tuần tự chỉ từ 0,129 đến 1,491 ms).
- **Mốc hòa vốn ($N = 2.000.000$):** Bản 4 luồng (`2,817 ms`, `1,13×`) và 8 luồng (`2,828 ms`, `1,12×`) lần đầu nhanh hơn bản tuần tự (`3,181 ms`) và đạt thời gian gần tương đương nhau.
- **Kích thước lớn nhất trong đợt đọc tệp ($N = 5.000.000$):** OpenMP 8 luồng đạt trung vị thấp nhất (`4,722 ms`, min–max `4,026–5,424 ms`), tương ứng `1,63×` so với tuần tự (`7,704 ms`, min–max `7,238–8,951 ms`). Khi tăng từ 4 lên 8 luồng, thời gian chỉ giảm thêm `0,600 ms` trong khi hiệu suất song song giảm từ `36,19%` xuống `20,39%`, phù hợp với giả thuyết phép tích vô hướng bị giới hạn bởi băng thông bộ nhớ chính (cường độ tính toán thấp: 2 FLOP / 16 byte đọc `double`) kết hợp chi phí OpenMP.
- **Độ ổn định mốc 1 luồng:** Ở $N = 1.000.000$, OpenMP 1 luồng trùng trung vị với bản tuần tự (`1,491 ms`, `100,00%`); ở $N = 5.000.000$, tỷ số chỉ chênh nhẹ (`7,476 ms` so với `7,704 ms`, `103,05%`), nằm trong biên độ dao động tự nhiên của 5 lượt đo.
- **Tỷ trọng đọc tệp (`io_ms`):** Ở $N = 5.000.000$, trung vị `io_ms` của bản tuần tự khoảng `58,69 giây` so với `7,704 ms` tính toán (chiếm `99,99%` `total_ms`). Ba biểu đồ cột (`dot_time.png`, `dot_speedup.png`, `dot_efficiency.png`) được tạo trực tiếp từ bảng tổng hợp bằng `script/plot_dot.ps1`.
