# Benchmark Project 2 trên máy TV2

Ngày 02/12/2026, máy TV2 đo cả ba phiên bản trên nền `600c172` với phần tích hợp benchmark trong working tree. Các bảng và biểu đồ dưới đây dùng cùng bộ CSV `benchmark_dynamic_*`.

## Môi trường đo

| Hạng mục | Cấu hình |
|---|---|
| Mã môi trường | `tv2-i5-12450h` |
| CPU | Intel Core i5-12450H, 8 lõi (4P + 4E), 12 luồng logic |
| RAM | Khoảng 15,65 GiB |
| Hệ điều hành | Windows 11 25H2, build 26200.9711 |
| Shell | Windows PowerShell 5.1 |
| Trình biên dịch | GCC 14.2.0 (MSYS2 Rev2, MinGW-w64 x86-64 UCRT) |
| OpenMP | GCC công bố `_OPENMP=201511` (OpenMP 4.5) |
| Cờ biên dịch | `-std=c++17 -O2 -fopenmp -Wall -Wextra` |

## Ma trận và phạm vi đo

- Dùng `N = 1.000.000`, `10.000.000` và `50.000.000`. Bản phân đoạn chạy với segment `16.384`, `65.536` và `262.144` phần tử. Kết quả chuẩn lần lượt là 78.498, 664.579 và 3.001.134 số nguyên tố.
- Mỗi cấu hình có một lượt khởi động và năm lượt lấy số liệu. Với từng `N`, mỗi vòng chạy sàng cơ sở trước rồi lần lượt chạy các cấu hình theo segment. Các lượt khởi động được kiểm tra kết quả và bỏ khỏi CSV.
- Mỗi lượt khởi chạy một tiến trình. Chỉ đếm số nguyên tố, không lưu danh sách kết quả. `setup_ms` đo xử lý tham số. `compute_ms` đo trọn lời gọi hàm sàng, gồm cấp phát, đánh dấu, đếm và cả sinh nguyên tố cơ sở đối với bản phân đoạn. `io_ms` bằng 0 vì đầu vào chỉ là tham số và việc in kết quả diễn ra sau khoảng đo. `total_ms` đo từ đầu `main` đến khi hoàn tất lời gọi hàm sàng. Đồng hồ dùng `std::chrono::steady_clock`. Đơn vị các trường thời gian là ms.
- Đợt đo ba phiên bản dùng cùng `N` và segment, với 1, 2, 4, 8 luồng yêu cầu cho lịch `dynamic` hiện có. Cột `threads` ghi số luồng yêu cầu. Một đợt đo kiểm chứng trước đó xác nhận số luồng thực tế khớp số yêu cầu ở cả bốn mức trên cùng máy. Bảng so sánh dựa trên median `compute_ms` và ghi độ phân tán min–max.

## Số đo tuần tự

| N | Cơ sở median (min–max), ms | Phân đoạn 16.384 median (min–max), ms | Cơ sở / phân đoạn |
|---:|---:|---:|---:|
| 1.000.000 | 1,462 (1,423–1,688) | 1,803 (1,767–2,002) | 0,81× |
| 10.000.000 | 38,620 (36,354–40,803) | 19,358 (17,802–20,655) | 2,00× |
| 50.000.000 | 383,738 (374,368–447,354) | 102,362 (99,163–114,005) | 3,75× |

Trong ba kích thước segment đã thử, segment 16.384 cho median thấp nhất ở cả ba giá trị `N`. Tỷ số ở bảng mô tả thay đổi thuật toán giữa hai bản tuần tự. Việc phân tích cache miss cần thêm số liệu từ bộ đếm phần cứng.

Để tạo biểu đồ median theo N từ bộ số liệu này, chạy `plot_sieve.ps1` với tham số `-SummaryPath` trỏ tới [CSV tổng hợp](benchmark_dynamic_summary.csv). Script ghi `benchmark_compute.png` vào thư mục `build/`, dùng các cấu hình tuần tự và trục thời gian logarit.

## Số đo ba phiên bản với lịch dynamic

Đợt đo chung có 48 cấu hình và 240 lượt, gồm 15 lượt sàng cơ sở, 45 lượt sàng phân đoạn tuần tự và 180 lượt OpenMP. Mọi lượt đều cho số nguyên tố đúng.

Tại `N = 50.000.000` và segment `16.384`, sàng cơ sở có median 383,738 ms. Sàng phân đoạn tuần tự cùng segment có median 102,362 ms và là mốc speedup cho các lượt OpenMP trong bảng.

| Số luồng OpenMP | Median (min–max), ms | Speedup | Efficiency |
|---:|---:|---:|---:|
| 1 | 107,526 (104,589–116,230) | 0,95× | 95,20% |
| 2 | 57,852 (56,496–59,269) | 1,77× | 88,47% |
| 4 | 33,034 (31,566–35,898) | 3,10× | 77,47% |
| 8 | 20,577 (18,628–22,272) | 4,97× | 62,18% |

- [CSV gốc của đợt đo ba phiên bản](benchmark_dynamic_raw.csv)
- [CSV tổng hợp của đợt đo ba phiên bản](benchmark_dynamic_summary.csv)

## Chạy lại trên Windows PowerShell

Chạy từ thư mục gốc. Các lệnh dưới đây tạo tệp mới trong `project2_segmented_sieve/build/`.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\project2_segmented_sieve\script\test_sieve.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\project2_segmented_sieve\script\benchmark_sieve.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\project2_segmented_sieve\script\summarize_sieve.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\project2_segmented_sieve\script\plot_sieve.ps1
```

Để lấy riêng số đo sàng cơ sở, chạy script benchmark với `-Variants basic`. Có thể chỉnh ma trận qua `-Sizes`, `-SegmentSizes` và `-Threads`. Với `N` ngoài ba giá trị mặc định, script lấy kết quả sàng cơ sở làm mốc đối chiếu và bỏ lượt tham chiếu khỏi CSV.

## Mốc so sánh OpenMP

Script tổng hợp lấy median của bản phân đoạn tuần tự chia cho median OpenMP tại cùng `N`, segment và môi trường đo để tính speedup. Efficiency (%) bằng `100 × speedup / số luồng yêu cầu`.

Với ma trận đầy đủ, `plot_sieve.ps1` tạo thêm `figures/p2-speedup.png` và `figures/p2-efficiency.png` trong thư mục xuất ảnh. Hai hình giữ segment 16.384 và lịch `dynamic`, mỗi đường ứng với một N. Thanh min–max của speedup lấy trung vị thời gian tuần tự chia lần lượt cho thời gian OpenMP lớn nhất và nhỏ nhất.

Hai hình `figures/p2-segment-seq.png` và `figures/p2-segment-omp.png` nhóm theo N và dùng ba cỡ segment. Hình tuần tự lấy trung vị sàng cơ sở chia cho trung vị phân đoạn tuần tự. Hai đầu thanh min–max giữ trung vị sàng cơ sở cố định và chia lần lượt cho thời gian phân đoạn tuần tự lớn nhất và nhỏ nhất. Hình OpenMP dùng trung vị phân đoạn tuần tự cùng N và segment chia cho trung vị OpenMP 8 luồng với lịch `dynamic`.

## So sánh lịch static và dynamic

Chạy trong `project2_segmented_sieve/` để đo lại hai lịch tại N = 50 triệu, segment 16.384 và 1, 2, 4, 8 luồng yêu cầu.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\benchmark_sieve.ps1 -CompareSchedules -Sizes 50000000 -SegmentSizes 16384
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\summarize_sieve.ps1 -InputPaths .\build\benchmark_schedule_raw.csv -OutputPath .\build\benchmark_schedule_summary.csv
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\plot_sieve.ps1 -SummaryPath .\build\benchmark_schedule_summary.csv
```

Chế độ so sánh dùng cùng executable cho cả hai lịch. Executable được build với `schedule(runtime)` và chọn `static` hoặc `dynamic,1` trước khi khởi chạy mỗi lượt OpenMP. Mỗi cấu hình có một lượt khởi động và năm lượt ghi CSV. Hai lịch dùng chung mốc tuần tự đo trong đợt này. Lệnh vẽ chỉ xuất `build/figures/p2-schedule.png`. Đợt đo `dynamic` trong các bảng trước dùng executable và CSV riêng.

Số liệu trên slide lấy từ đợt đo ngày 05/12/2026 trên máy TV2, với chế độ `-CompareSchedules` trong working tree trên nền `d99e734`. Bộ lưu có 50 lượt đo cho 10 cấu hình. [CSV gốc](benchmark_schedule_raw.csv) · [CSV tổng hợp](benchmark_schedule_summary.csv)

<a id="cache"></a>

## Khảo sát cỡ đoạn và bộ nhớ đệm ngày 18/12/2026

Đợt bổ sung ở mục 2.7.2 dùng máy TV2 i5-12450H và mã nguồn C++ tại `08a5b8c`. Biên dịch `script/benchmark_sieve.cpp` cùng ba tệp `src/sieve_*.cpp` bằng g++ 14.2.0 với `-std=c++17 -O2 -fopenmp -Wall -Wextra`. Xem [lệnh vẽ và đo lại](../../README.md#khảo-sát-kích-thước-đoạn-và-cache-mục-272).

| Dữ liệu gốc | Cách chạy | Cỡ đoạn (KiB) | Số lượt |
|---|---|---|---:|
| [Tuần tự](sieve_cache_seq.csv) | Mỗi tiến trình chạy trên CPU logic 2 (lõi P) hoặc 8 (lõi E) | 8, 16, 24, 32, 40, 48, 64, 128, 256, 512, 1024, 2048 | 216 |
| [OpenMP](sieve_cache_omp8.csv) | Yêu cầu 8 luồng, lịch `dynamic`, không cố định lõi | 16, 24, 32, 40, 48, 64 | 54 |

Mỗi đợt khởi tạo bộ sinh số giả ngẫu nhiên với seed 36. Các cấu hình được xáo trộn lại ở mỗi vòng. Vòng 0 để khởi động, các vòng 1–9 được lưu trong CSV. Mỗi lượt khởi chạy một tiến trình mới. Cột `run` xác định vòng, `order` là vị trí trong vòng. Mỗi phần tử của đoạn dùng một byte. Mọi lượt đều đếm đúng 3.001.134 số nguyên tố đến 50.000.000.

Thời gian `compute_ms` gồm tạo danh sách nguyên tố cơ sở, cấp phát, sàng và đếm. Điểm trên biểu đồ là trung vị, thanh dọc thể hiện khoảng nhỏ nhất đến lớn nhất. Tỷ lệ thay đổi bằng `100 × (trung vị sau / trung vị trước − 1)` từ số đo chưa làm tròn. Số vòng nhanh hoặc chậm hơn được tính bằng cách ghép theo `run` trong cùng đợt. Giữ riêng bộ này với 240 lượt ban đầu và 50 lượt so sánh lịch.

Trong `cache_summary.csv`, `segments` là số đoạn K. Với mỗi số nguyên tố q có q² ≤ N, vòng lặp xét q từ đoạn chứa q² đến đoạn cuối. Tổng số lần tìm bội đầu (`starts`) là tổng của `K - (q*q - 2) // B`. Tổng số lần gạch bội (`stores`) là tổng của `N // q - q + 1`, gồm cả bội đã gạch. Hai đại lượng được tính từ thuật toán và loại trừ bước tạo nguyên tố cơ sở.

Windows ghi nhận L1 dữ liệu 48 KiB trên lõi P, 32 KiB trên lõi E, dòng cache 64 byte. Khảo sát đo thời gian trên một lõi mỗi loại. Chưa đo trực tiếp số lần trượt cache hoặc kiểm soát xung nhịp. Kết quả không xác định được riêng phần thời gian do trượt cache gây ra.
