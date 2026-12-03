# Nhom36_TTSS

Đồ án môn Lập trình Tính toán Song song.

## Project 1: Tích vô hướng của hai vector (`project1_vector_dot`)

### Quy ước
- Kiểu dữ liệu: `double`, sai số cho phép: `10^-6`.
- Dữ liệu đầu vào: sinh bằng chương trình `sinh_dl` và lưu trong thư mục `project1_vector_dot/data/` theo định dạng:
  - Dòng 1: số nguyên dương `N` (kích thước vector).
  - Dòng 2: `N` phần tử của vector `a` (phân phối đều trong `[-10.0, 10.0]`, độ chính xác 17 chữ số).
  - Dòng 3: `N` phần tử của vector `b`.
- Phạm vi đo thời gian: tách riêng thời gian tính toán (`time_ms`), thời gian đọc file (`io_ms`) và tổng thời gian (`total_ms`).
- Định dạng kết quả đầu ra:
  ```text
  ket_qua = <gia_tri_phep_toan>
  time_ms = <thoi_gian_tinh_toan>
  io_ms = <thoi_gian_doc_file>
  total_ms = <tong_thoi_gian>
  ```

### Biên dịch (chạy trong thư mục `project1_vector_dot/`)
```bash
g++ -O3 -std=c++17 -Wall -Wextra src/sinh_dl.cpp -o build/sinh_dl
g++ -O3 -std=c++17 -Wall -Wextra src/main.cpp src/dot_seq.cpp -o build/seq_dot
g++ -O3 -std=c++17 -Wall -Wextra -fopenmp src/main.cpp src/dot_omp.cpp -o build/par_dot
```

### Cú pháp chạy chương trình (CLI)
- Sinh dữ liệu:
  ```bash
  ./build/sinh_dl <N> <seed> <file_output>
  ```
- Bản tuần tự:
  ```bash
  ./build/seq_dot <file_input>
  ```
- Bản song song (OpenMP):
  ```bash
  ./build/par_dot <file_input> <num_threads>
  ```

### Ví dụ chạy thử
```bash
cd project1_vector_dot
./build/sinh_dl 100000 42 data/vec_100k.txt
./build/seq_dot data/vec_100k.txt
./build/par_dot data/vec_100k.txt 4
```

### Kiểm thử tính đúng

Từ thư mục gốc repo trên Windows, với `g++` (MinGW có OpenMP) trong `PATH`, chạy:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\project1_vector_dot\script\test_dot.ps1
```

Bộ test chạy 7 ca với 16 phép kiểm tra cho `dot_seq` và `dot_omp`, dùng sai số tuyệt đối `1e-6` cho các kết quả số. Script trả mã khác 0 nếu build hoặc kiểm thử thất bại.

### Benchmark và tổng hợp số đo

Từ thư mục `project1_vector_dot`, chạy trong Windows PowerShell có MinGW `g++` hỗ trợ OpenMP:

```powershell
New-Item -ItemType Directory -Force .\build | Out-Null
g++ -O3 -std=c++17 src/sinh_dl.cpp -o build/sinh_dl.exe
g++ -O3 -std=c++17 src/main.cpp src/dot_seq.cpp -o build/seq_dot.exe
g++ -O3 -std=c++17 -fopenmp src/main.cpp src/dot_omp.cpp -o build/par_dot.exe
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\benchmark_dot.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\script\summarize_dot.ps1
```

Script đo sinh đầu vào theo seed 42, chạy 5 lượt cho mỗi cấu hình và ghi 100 dòng vào `build/benchmark_raw.csv`. Script tổng hợp đọc file đó để tạo `build/benchmark_summary.csv` với 20 dòng. Để vẽ ba biểu đồ của lượt đo mới, chạy `powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\script\plot_dot.ps1 -SummaryPath .\build\benchmark_summary.csv`. Có thể chạy riêng script tổng hợp khi file số đo gốc đã có. Bản số liệu dùng cho báo cáo và môi trường đo nằm trong [results](project1_vector_dot/results/benchmark_notes.md).

Để vẽ lại từ CSV đã lưu trong `results/`, chạy từ thư mục `project1_vector_dot`. Ba hình chung dùng năm kích thước từ 100 nghìn đến 5 triệu. Hình 100 triệu dùng bộ số đo riêng với dữ liệu sinh trong RAM. Các ảnh PNG được ghi vào `build/`.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\script\plot_dot.ps1
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\script\plot_dot_100m.ps1
```


## Project 2: Sàng số nguyên tố phân đoạn (`project2_segmented_sieve`)

### Quy ước
- Kiểu dữ liệu: `std::int64_t` cho cận `N`, kích thước đoạn `segment_size` và số nguyên tố; `std::uint8_t` cho mảng đánh dấu `is_prime`.
- Thành phần mã nguồn trong `project2_segmented_sieve/src/`:
  - `sieve_basic.cpp`: sàng cơ bản (`sieve_basic_primes`, `sieve_basic_count`).
  - `sieve_seq.cpp`, `main_seq.cpp`: sàng phân đoạn tuần tự.
  - `sieve_omp.cpp`, `main_omp.cpp`: sàng phân đoạn song song bằng OpenMP.

### Biên dịch (chạy trong thư mục `project2_segmented_sieve/`)
```powershell
New-Item -ItemType Directory -Force .\build | Out-Null
g++ -O3 -std=c++17 -Wall -Wextra src/main_seq.cpp src/sieve_seq.cpp src/sieve_basic.cpp -o build/sieve_seq.exe
g++ -O3 -std=c++17 -Wall -Wextra -fopenmp src/main_omp.cpp src/sieve_omp.cpp src/sieve_seq.cpp src/sieve_basic.cpp -o build/sieve_omp.exe
```

### Cú pháp chạy chương trình (CLI)
- Bản tuần tự:
  ```powershell
  .\build\sieve_seq.exe [N] [segment_size]
  ```
- Bản song song (OpenMP):
  ```powershell
  .\build\sieve_omp.exe [N] [segment_size] [num_threads]
  ```

### Ví dụ chạy thử
```powershell
cd project2_segmented_sieve
.\build\sieve_seq.exe 10000000 32768
.\build\sieve_omp.exe 10000000 32768 4
```

### Kiểm thử, benchmark và biểu đồ

Chạy từ thư mục gốc repo bằng Windows PowerShell 5.1, với MinGW `g++` hỗ trợ OpenMP trong `PATH`.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\project2_segmented_sieve\script\test_sieve.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\project2_segmented_sieve\script\benchmark_sieve.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\project2_segmented_sieve\script\summarize_sieve.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\project2_segmented_sieve\script\plot_sieve.ps1
```

Bộ test đối chiếu danh sách và số lượng nguyên tố của ba phiên bản trên ca nhỏ, rồi kiểm tra số đếm ở `N` lớn. Script benchmark tự build cả ba bản với `-std=c++17 -O2 -fopenmp -Wall -Wextra`. Ma trận mặc định dùng ba giá trị `N` là 1 triệu, 10 triệu và 50 triệu, ba kích thước segment và các mức 1, 2, 4, 8 luồng yêu cầu. Bản OpenMP chạy theo lịch `dynamic` hiện có. Mỗi cấu hình có một lượt khởi động và 5 lượt ghi vào CSV.

Các lệnh ghi kết quả của lượt chạy mới vào `project2_segmented_sieve/build/`. Bộ số liệu dùng cho báo cáo nằm trong `project2_segmented_sieve/results/benchmark_dynamic_*.csv`. Cột `threads` ghi số luồng yêu cầu. `compute_ms` đo trọn lời gọi hàm đếm, gồm cấp phát và sinh nguyên tố cơ sở với bản phân đoạn. Speedup của OpenMP dùng median của bản phân đoạn tuần tự cùng `N` và segment làm mốc. Efficiency chia speedup cho số luồng yêu cầu. [Môi trường và số đo](project2_segmented_sieve/results/benchmark_notes.md)
