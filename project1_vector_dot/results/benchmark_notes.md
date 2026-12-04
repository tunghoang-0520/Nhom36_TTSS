# Ghi chú benchmark Project 1

TV3 (Nguyễn Thiện Nhân) thực hiện đợt đo ban đầu ngày 30/11/2026 trên nhánh `feat/p1-dot-benchmark`. Mốc mã nguồn đã dùng là `1e06454`.

## Môi trường đo

| Hạng mục | Cấu hình |
|---|---|
| CPU | AMD Ryzen 7 170 with Radeon Graphics, 8 lõi vật lý, 16 luồng logic |
| RAM khả dụng cho hệ điều hành | Khoảng 15,25 GiB |
| Hệ điều hành | Windows 11 26H2, build 26300 |
| Shell | Windows PowerShell 5.1 |
| Trình biên dịch | GCC 16.2.0, MinGW-w64 x86_64 UCRT POSIX SEH |
| OpenMP | GNU libgomp (`libgomp-1.dll`), trình biên dịch công bố `_OPENMP=202111` |
| Cờ biên dịch | `-O3 -std=c++17` cho cả ba chương trình, thêm `-fopenmp` cho bản song song |

## Phương pháp đo

- Dùng năm kích thước 100.000, 500.000, 1.000.000, 2.000.000 và 5.000.000 phần tử trên mỗi vector. Với từng kích thước, sinh một file bằng seed 42 và dùng lại file đó cho cả bốn cấu hình.
- Mỗi kích thước có 5 vòng đo. Trong mỗi vòng chạy theo thứ tự tuần tự, OpenMP 1 luồng, 2 luồng và 4 luồng. Tổng cộng 100 lượt. Script không có lượt warm-up riêng. Các lượt thử trước đó không nằm trong CSV này.
- Mỗi lượt khởi chạy một tiến trình và đọc lại dữ liệu. `io_ms` gồm mở và đọc file văn bản, phân tích số và chuẩn bị hai vector. `time_ms` đo lời gọi hàm tính, bao gồm chi phí OpenMP phát sinh trong hàm. `total_ms` bao phủ hai giai đoạn trên và kết thúc trước khi in kết quả. Thời gian sinh dữ liệu được thực hiện trước các lượt đo.
- Script đối chiếu mỗi kết quả với lượt tuần tự đầu tiên của cùng kích thước, dùng sai số tuyệt đối tối đa `1e-6`.
- Tóm tắt min, median và max từ 5 giá trị `time_ms` của mỗi cấu hình. Speedup bằng median tuần tự chia cho median OpenMP cùng kích thước. Efficiency (%) bằng speedup chia cho số luồng OpenMP yêu cầu, nhân 100.

## Tệp kết quả

- [benchmark_raw.csv](benchmark_raw.csv) chứa 100 lượt đo với seed, phiên bản, số luồng, số thứ tự lượt, kết quả tích vô hướng và ba trường thời gian.
- [benchmark_summary.csv](benchmark_summary.csv) chứa 20 dòng thống kê, mỗi dòng tổng hợp 5 lượt.

## Nhận xét từ bộ số đo

| Số phần tử | Median tuần tự (ms) | Median OpenMP 4 luồng (ms) | Speedup 4 luồng |
|---:|---:|---:|---:|
| 100.000 | 0,098 | 1,197 | 0,082× |
| 500.000 | 0,512 | 2,002 | 0,256× |
| 1.000.000 | 1,590 | 2,235 | 0,711× |
| 2.000.000 | 3,003 | 2,735 | 1,098× |
| 5.000.000 | 9,256 | 4,716 | 1,963× |

OpenMP 4 luồng chậm hơn bản tuần tự ở ba kích thước đầu. Speedup tăng theo kích thước trong bộ số liệu này. Ở 1.000.000 phần tử, OpenMP 1 luồng có median 1,379 ms, tương ứng 1,153× so với bản tuần tự. Tuy nhiên, các số đo tuần tự ở kích thước này dao động từ 0,979 đến 2,859 ms. Tỷ lệ 115,3% ở dòng OpenMP 1 luồng là phép chia hai median đo được, nên chỉ mô tả kết quả của 5 lượt trên máy này. Chi phí tạo và phối hợp luồng là một khả năng giải thích cho các số đo ở kích thước nhỏ, nhưng thí nghiệm chưa đo riêng chi phí đó.

## Đợt đo mở rộng

Bộ ban đầu có 60 lượt ở ba kích thước. Ngày 03/12/2026, đợt bổ sung dùng cùng quy trình đọc file văn bản và seed 42, thêm 40 lượt ở N = 2.000.000 và 5.000.000. Hai CSV hiện chứa 100 lượt và 20 cấu hình cho năm kích thước. Speedup 4 luồng lần lượt đạt 1,10× và 1,96× ở hai mức bổ sung. Ba biểu đồ chung được tạo từ bảng tổng hợp bằng `script/plot_dot.ps1`.

Thử nghiệm riêng tại N = 100.000.000 sinh hai vector trong RAM với seed 42 trước khi đo hàm tính. [CSV riêng](dot_100m_compute_raw.csv) chứa 20 lượt. Median tuần tự là 106,17 ms và OpenMP 4 luồng là 42,94 ms (2,47×).
