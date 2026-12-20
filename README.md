# Nhom36_TTSS

Đồ án Lập trình tính toán song song. Dùng Windows PowerShell 5.1 và MinGW-w64 `g++` hỗ trợ C++17, OpenMP. Dữ liệu sinh và kết quả chạy mới nằm trong `build/`.

## Project 1 · Tích vô hướng

Chạy các lệnh trong `project1_vector_dot/`.

### Biên dịch

```powershell
New-Item -ItemType Directory -Force .\build | Out-Null
g++ -std=c++17 -O2 -Wall -Wextra src/sinh_dl.cpp -o build/sinh_dl.exe
g++ -std=c++17 -O2 -Wall -Wextra src/main.cpp src/dot_seq.cpp -o build/seq_dot.exe
g++ -std=c++17 -O2 -Wall -Wextra -fopenmp src/main.cpp src/dot_omp.cpp -o build/par_dot.exe
```

### Sinh dữ liệu và chạy demo

```powershell
.\build\sinh_dl.exe 1000 42 .\build\vec_demo.txt
.\build\seq_dot.exe .\build\vec_demo.txt
.\build\par_dot.exe .\build\vec_demo.txt 4
```

`sinh_dl.exe` nhận `N`, seed và đường dẫn đầu ra. Hai bản tính đọc cùng file. Số `4` là số luồng OpenMP yêu cầu.

### Kiểm thử và benchmark

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\test_dot.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\benchmark_dot.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\summarize_dot.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\plot_dot.ps1 -SummaryPath .\build\benchmark_summary.csv
```

Ma trận mặc định dùng `N = 100.000`, `500.000`, `1.000.000`, `2.000.000` và `5.000.000`. Mỗi mốc có bản tuần tự và OpenMP 1, 2, 4, 8 luồng, mỗi cấu hình 5 lượt. Tổng cộng **125 lượt**. Chạy `plot_dot.ps1` với tham số mặc định để vẽ lại từ CSV đã lưu. [PCAM](project1_vector_dot/PCAM.md) · [Phương pháp và số đo](project1_vector_dot/results/benchmark_notes.md)

## Project 2 · Sàng số nguyên tố phân đoạn

Chạy các lệnh trong `project2_segmented_sieve/`. Demo sau đếm **10 số nguyên tố** với `N = 30` và segment `10`.

```powershell
New-Item -ItemType Directory -Force .\build | Out-Null
g++ -std=c++17 -O2 -Wall -Wextra src/main_seq.cpp src/sieve_seq.cpp src/sieve_basic.cpp -o build/sieve_seq.exe
g++ -std=c++17 -O2 -Wall -Wextra -fopenmp src/main_omp.cpp src/sieve_omp.cpp src/sieve_seq.cpp src/sieve_basic.cpp -o build/sieve_omp.exe
.\build\sieve_seq.exe 30 10
.\build\sieve_omp.exe 30 10 4
```

### Kiểm thử và benchmark

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\test_sieve.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\benchmark_sieve.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\summarize_sieve.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\plot_sieve.ps1
```

Benchmark tự build ba phiên bản và đo ở `N = 1.000.000`, `10.000.000` và `50.000.000`. Bản OpenMP dùng lịch `dynamic`. Ma trận có 48 cấu hình và **240 lượt đo**. Speedup OpenMP lấy bản phân đoạn tuần tự cùng `N` và segment làm mốc. [PCAM](project2_segmented_sieve/PCAM.md) · [Phương pháp và số đo](project2_segmented_sieve/results/benchmark_notes.md)

Các lệnh trên tạo `build/benchmark_raw.csv`, `build/benchmark_summary.csv` và bốn ảnh `p2-speedup.png`, `p2-efficiency.png`, `p2-segment-seq.png`, `p2-segment-omp.png` trong `build/figures/`.

### So sánh lịch static và dynamic

Chạy thêm ba lệnh sau trong `project2_segmented_sieve/` để đo ở N = 50 triệu, segment 16.384 và 1, 2, 4, 8 luồng.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\benchmark_sieve.ps1 -CompareSchedules -Sizes 50000000 -SegmentSizes 16384
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\summarize_sieve.ps1 -InputPaths .\build\benchmark_schedule_raw.csv -OutputPath .\build\benchmark_schedule_summary.csv
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\plot_sieve.ps1 -SummaryPath .\build\benchmark_schedule_summary.csv
```

Đợt này tạo **50 lượt đo**, lưu hai CSV riêng và xuất `build/figures/p2-schedule.png`. Cả hai quy trình tạo CSV từ lượt chạy mới.

### Khảo sát kích thước đoạn và cache (mục 2.7.2)

Chạy trong `project2_segmented_sieve/`. Phần này dùng Python 3.10 trở lên, chỉ cần thư viện chuẩn.

**Vẽ lại từ số liệu báo cáo.** Lệnh sau đọc 216 lượt tuần tự và 54 lượt OpenMP trong `results/`. Có thể chạy trên máy không có hai loại lõi hoặc chưa cài trình biên dịch C++.

```powershell
python -B .\script\plot_sieve_cache.py
```

Mở `build/cache_report/p2-cache-seq.svg` và `p2-cache-omp8.svg` bằng trình duyệt. Cùng thư mục có `cache_summary.csv` (30 cấu hình) và `so_lieu_cache.tex` cho Hình 2.4. Để kiểm tra nhanh, ở 8 luồng, trung vị tại 16 và 32 KiB lần lượt là 19,1132 và 17,7297 ms. Kết quả được tính từ cùng đợt đo bổ sung.

**Đo lại trên máy có lõi P và E.** Cần Windows x64, Python 64-bit và MinGW-w64 `g++` hỗ trợ OpenMP trong `PATH`. Chạy lệnh đầu để xem các CPU logic được phép dùng.

```powershell
python -B .\script\measure_sieve_cache.py --list-cpus
```

Chọn một CPU thuộc nhóm `EfficiencyClass` cao hơn cho P và một CPU thuộc nhóm thấp hơn cho E. Ví dụ trên i5-12450H của nhóm dùng CPU 2 và 8. Nếu máy chỉ có một nhóm, dùng lệnh vẽ từ CSV đã lưu ở trên.

```powershell
python -B .\script\measure_sieve_cache.py --p-cpu 2 --e-cpu 8
python -B .\script\plot_sieve_cache.py --input .\build\cache --output .\build\cache_new
```

Lệnh đo tự biên dịch chương trình, kiểm tra số đếm và ghi hai CSV cùng `environment.json` vào `build/cache/`. Để chạy lần nữa, thêm `--output .\build\cache_2` vào lệnh đo và đổi `--input` ở lệnh vẽ thành cùng đường dẫn. Chọn thư mục xuất hình khác nếu muốn giữ cả hai lần vẽ. Thời gian đo lại phụ thuộc máy và tải nền. Xem [phương pháp và giới hạn của phép đo](project2_segmented_sieve/results/benchmark_notes.md#cache).
