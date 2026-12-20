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
- Thời gian: 30/11/2026, cập nhật 03/12/2026.
- Người sử dụng: Nguyễn Thiện Nhân (TV3).
- Công cụ/mô hình: OpenAI Codex.
- Mục đích: Học quy trình benchmark tích vô hướng và tự chạy thí nghiệm trên máy đo.
- Prompt hoặc tóm tắt prompt: Hướng dẫn từng bước cách chạy chương trình tuần tự/OpenMP, tách kết quả PowerShell, ghi CSV, mở rộng từ một kích thước lên ba kích thước và tính median, min–max, speedup, efficiency. Hỗ trợ ghi lại cách đo và đóng góp của TV3.
- Phần TV3 trực tiếp thực hiện: Biên dịch ba chương trình C++, sinh dữ liệu và chạy thử hai phiên bản trên cùng đầu vào trong VS Code. Tự áp dụng mẫu lọc `time_ms` để lấy và chuyển `io_ms` thành số. Tạo file script và thực hành ghép kết quả tuần tự/OpenMP thành CSV thử theo hướng dẫn. Chạy các bản script trên máy đo, kiểm tra số lượt 10, 20 và 60 qua Terminal, chạy script tổng hợp, xem bảng 12 cấu hình và lưu hai CSV vào `results/`.
- Phần AI hỗ trợ và đã sử dụng: Đưa mẫu PowerShell đơn giản để gọi chương trình, đọc đầu ra và tạo dòng CSV. Cung cấp các bản mã mở rộng cho `benchmark_dot.ps1` và mã `summarize_dot.ps1`, gồm ma trận kích thước/luồng, vòng lặp, thiết lập PATH MinGW, kiểm tra mã thoát và sai số, ghi CSV, nhóm dữ liệu và tính thống kê. Hướng dẫn tạo thư mục `results/` và sao chép các CSV, rồi hỗ trợ rà soát số liệu và soạn ghi chú đo, README và mục đóng góp.
- Đợt mở rộng: Theo yêu cầu của TV3, Codex chạy thêm 40 lượt với 2 và 5 triệu phần tử, cập nhật script benchmark và viết script vẽ ba biểu đồ cột. Codex cũng thực hiện phép thử riêng ở 100 triệu phần tử với dữ liệu sinh trong RAM và viết script vẽ biểu đồ từ 20 lượt đo riêng.
- Kết quả dùng cho báo cáo: Bộ chính gồm 100 lượt và 20 cấu hình. Hai CSV của bộ chính dùng dữ liệu đọc từ file.
- Kiểm chứng: TV3 chạy hai bản trên cùng file thử, thấy kết quả tích vô hướng khớp, rồi xác nhận mỗi cấu hình có 5 lượt trong CSV ban đầu. Codex đối chiếu hai file trong `results/` với bản sinh trong `build/`, kiểm tra đủ 60 kết quả trong sai số `1e-6` và tính lại min, median, max, speedup, efficiency cho bảng 12 dòng ban đầu. Sau khi mở rộng, Codex kiểm tra 100 lượt, đối chiếu 20 dòng tổng hợp với CSV gốc và chạy lại bộ test đạt 16/16.
- Commit/issue liên quan: Nhánh `feat/p1-dot-benchmark`, mốc mã nguồn `1e06454`. Phần mở rộng và biểu đồ ở nhánh `feat/p1-benchmark-charts`.

### 4
- Thời gian: 23/11/2026
- Người sử dụng: Quang Hien
- Công cụ/mô hình: Claude Code (extension VS Code), mô hình Claude Opus 5.5
- Mục đích: Rà soát mã `project1_vector_dot/src/dot_omp.cpp` và `project2_segmented_sieve/src/sieve_basic.cpp`, đề xuất hướng cải tiến kèm lí do.
- Prompt hoặc tóm tắt prompt: "Đưa ra hướng cải tiến và lí do tại các code thuật toán dot_omp và sieve_basic"
- Kết quả: Danh sách đề xuất dưới đây. Đây là đề xuất từ việc đọc mã, **chưa áp dụng, chưa build lại, chưa đo**. Mọi nhận định về hiệu năng là giả thuyết, cần đo bằng công cụ của nhóm trước khi kết luận.

  **A. `dot_omp` (Project 1)**

  | # | Hướng cải tiến | Lí do |
  |---|---|---|
  | A1 | Đổi `int n = a.size()` và biến lặp `int i` sang `std::int64_t` (hoặc `std::ptrdiff_t`) | `size()` trả về `size_t`; ép về `int` sẽ tràn khi N > 2³¹−1. OpenMP 4.5 hỗ trợ biến lặp 64-bit.
  | A2 | Dùng `#pragma omp parallel for simd reduction(+:sum)` và duyệt qua con trỏ `a.data()`, `b.data()` | Với `double`, khi không có `-ffast-math` compiler không được đổi thứ tự cộng nên thường không vector hóa vòng reduction. Mệnh đề `simd` cho phép đổi thứ tự trong phạm vi reduction. Lợi ích có thể chỉ rõ khi dữ liệu nằm trong cache; với N lớn bài toán bị giới hạn bởi băng thông bộ nhớ (suy luận, chưa đo). |
  | A3 | Thêm mệnh đề `if(n >= threshold)` để chạy tuần tự khi vector nhỏ | Chi phí tạo/đồng bộ team thread (cỡ micro giây) có thể lớn hơn thời gian tính với N nhỏ. Ngưỡng phải chọn từ số đo, không đặt tùy ý. |
  | A4 | (Tùy chọn) Biến thể cộng gộp tất định: mỗi thread ghi tổng cục bộ vào mảng `partial[tid]` (có padding chống false sharing), sau đó cộng theo thứ tự `tid` cố định | Thứ tự kết hợp của `reduction` trong GCC không được chuẩn bảo đảm, nên kết quả `double` có thể lệch ở các bit cuối giữa các lần chạy dù cùng số thread. Bản tất định giúp test tái lập được. Nên giữ bản `reduction` làm bản chính vì đúng yêu cầu đề. |
  | A5 | (Tùy chọn) Tích lũy bằng Kahan/Neumaier trong từng thread, hoặc dùng `long double` cho tổng cục bộ | Giảm sai số làm tròn khi N lớn hoặc dữ liệu có độ lớn chênh lệch. Đổi lại chậm hơn, nên chỉ dùng làm biến thể so sánh sai số. |
  | A6 | Ghi rõ trong tài liệu/test: so sánh với `dot_seq` theo ngưỡng sai số tương đối, không so sánh bằng nhau tuyệt đối | Chia miền chỉ số làm đổi thứ tự cộng số thực. Ngưỡng cần cả nhóm chốt (việc đang chờ). |

  **B. `sieve_basic` (Project 2)**

  | # | Hướng cải tiến | Lí do |
  |---|---|---|
  | B1 | Đổi N, `i`, `j` sang `std::int64_t`; điều kiện vòng ngoài viết `i <= n / i` | Với `int`: khi n gần `INT_MAX` thì `i * i` tràn (46341² > 2³¹−1), `j += i` có thể vượt `INT_MAX` và `n + 1` tràn. Tràn số có dấu là UB. Viết `i <= n / i` tránh phải nhân. |
  | B2 | Đổi mảng đánh dấu từ `std::vector<int>` sang `std::vector<std::uint8_t>` (hoặc `char`) | `int` tốn 4 byte cho mỗi số: N = 10⁹ cần khoảng 4 GB, còn N = 4·10⁹ cần khoảng 16 GB, vượt RAM máy đo 15,6 GB; `uint8_t` giảm 4 lần (khoảng 1 GB và 4 GB tương ứng). Mảng nhỏ hơn cũng ít áp lực cache hơn (suy luận, chưa đo cache miss). Không dùng `vector<bool>` làm bản chính vì truy cập qua proxy bit chậm hơn, nhưng có thể là biến thể để so sánh bộ nhớ. |
  | B3 | Đưa `build_prime_flag` vào anonymous namespace (hoặc `static`) và tự kiểm tra `n < 2` bên trong | Hàm hiện có external linkage, dễ trùng tên khi link chung với mã của TV1/TV3. Nếu gọi với `n = 0` thì `flag[1]` truy cập ngoài mảng (UB); hiện chỉ an toàn nhờ hàm gọi đã kiểm tra trước. |
  | B4 | Gọi `primes.reserve(...)` theo ước lượng π(N) ≈ N / (ln N − 1.1) | Tránh cấp phát lại nhiều lần khi N lớn. |
  | B5 | Kiểu trả về của `count`: `std::int64_t` | Thống nhất với N 64-bit, tránh phải đổi giao diện về sau. |
  | B6 | Chốt giao diện `sieve.hpp` với TV3, TV1 (kiểu N, kiểu phần tử trong danh sách nguyên tố, hàm đếm) trước khi họ viết bản phân đoạn | Theo quy ước, mọi phiên bản dùng chung giao diện. `vector<int64_t>` tốn gấp đôi bộ nhớ so với `vector<int>`, cần cân nhắc theo N tối đa trong ma trận đo. |
  | B7 | **Không** đưa tối ưu thuật toán (chỉ sàng số lẻ, wheel) vào bản cơ sở; nếu làm thì tách thành biến thể riêng | Bản cơ sở là mốc so sánh. Tối ưu nó sẽ làm lẫn hiệu quả của "phân đoạn" với hiệu quả của tối ưu khác, trái với quy tắc báo cáo riêng cải thiện thuật toán và cải thiện do song song. |

- Phần đã sử dụng: Project 1 tiếp nhận ý tưởng ở A1 là đổi kiểu của `n` và chỉ số `i` trong `dot_omp` để xử lý kích thước vector vượt giới hạn của `int`. Kết quả prompt đề xuất `std::int64_t` hoặc `std::ptrdiff_t`. Project 2 áp dụng B1 (dùng `std::int64_t` cho `n`, `i`, `j` và điều kiện `i <= n / i`), B2 (dùng `std::vector<std::uint8_t>` cho mảng đánh dấu), B3 (đưa `build_prime_flag` vào anonymous namespace và xử lý `n < 2` trong hàm), B5 (trả về số lượng nguyên tố bằng `std::int64_t`) và phần B6 về thống nhất kiểu dữ liệu của giao diện trong `sieve.hpp`.
- Chỉnh sửa của nhóm: Ở Project 1, dùng `std::size_t` cho `n` và chỉ số `i` trong `dot_omp` để khớp với kiểu kích thước của `std::vector<double>`. Trên MinGW 64-bit, `std::size_t` rộng 64 bit.
- Kiểm chứng: biên dịch với `g++ -std=c++17 -O2 -fopenmp -Wall -Wextra`. Project 1 dùng `dot_omp.cpp` tại `5eef086` và bộ test của PR #7, đạt 16/16 phép đối chiếu với đáp án. Project 2 dùng `sieve_basic.cpp` và `sieve.hpp` tại `2e45d69`. Chương trình kiểm tra tạm đối chiếu đúng số lượng nguyên tố với 8 giá trị `N` (`-1`, `0`, `1`, `2`, `25`, `30`, `100`, `1.000.000`) và đúng danh sách ở 3 giá trị `N` (`-1`, `2`, `30`). Chưa đo hiệu năng trước và sau thay đổi, chưa chạy bộ test tích hợp ba phiên bản sàng.
- Commit/issue liên quan: Project 1 — `5eef086` (`refactor(p1): use size_t for vector size instead of int`). Project 2 — `2e45d69` (`refactor(p2): use 64-bit types in basic sieve`)

### 5
- Thời gian: 02/12/2026
- Người sử dụng: Trần Quang Hiển (TV2)
- Công cụ/mô hình: Codex
- Mục đích: Xử lý nguy cơ tràn số khi tính `n + 1` trong sàng cơ sở của Project 2.
- Prompt hoặc tóm tắt prompt: Giải thích cách chặn tràn số với `INT64_MAX`
- Kết quả: thêm kiểm tra kích thước trong `project2_segmented_sieve/src/sieve_basic.cpp`. Khi `n >= flag.max_size()`, hàm ném `std::length_error` trước khi tính `n + 1`.
- Phần đã sử dụng: Thêm `#include <stdexcept>` và đặt điều kiện kiểm tra sau nhánh `n < 2`, ngay trước `flag.assign(n + 1, 1)`.
- Chỉnh sửa của nhóm: không
- Kiểm chứng: Biên dịch bằng `g++ -std=c++17 -O2 -fopenmp -Wall -Wextra`. Chương trình kiểm tra tạm xác nhận cả hàm đếm và hàm trả danh sách ném `std::length_error` với `INT64_MAX` và cho kết quả đúng với `n = -1, 1, 2, 30`. Sau khi liên kết lại, bản phân đoạn tuần tự đếm được 78.498 số nguyên tố với `N = 1.000.000` và segment 32.768.
- Commit/issue liên quan: Project 2 — `59c0f4f` (`fix(p2): guard basic sieve allocation size`)

### 6
- Thời gian: 02/12/2026
- Người sử dụng: Trần Quang Hiển (TV2)
- Công cụ/mô hình: Codex
- Mục đích: Viết bộ test tự động cho Project 2 và rà soát bản sàng phân đoạn tuần tự
- Prompt hoặc tóm tắt prompt: Viết test cho `N < 2`, `N = 2`, số chính phương, đoạn cuối thiếu phần tử và số nguyên tố sát biên. Đối chiếu danh sách và số lượng nguyên tố của hai bản tuần tự
- Kết quả: Thêm `project2_segmented_sieve/test/test_sieve.cpp` và `project2_segmented_sieve/script/test_sieve.ps1`. Bộ test kiểm tra đáp án biết trước, hai kích thước lớn, đoạn vượt `INT32_MAX`, segment không hợp lệ và giới hạn cấp phát của sàng cơ sở
- Phần đã sử dụng: Mã 14 ca test và script build/chạy theo cách tổ chức của `project1_vector_dot/script/test_dot.ps1`. Tham khảo các ca biên trong bản test tuần tự của nhóm trước commit `f1cc399`.
- Chỉnh sửa của nhóm: Không
- Kiểm chứng: Chạy `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\project2_segmented_sieve\script\test_sieve.ps1` với `g++ -std=c++17 -O2 -fopenmp -Wall -Wextra`, đạt 14/14 ca. Khi đổi đáp án cho `N = 1.000.000` thành 78.499 trong bản test tạm, chương trình báo 13/14 ca đạt và trả mã thoát 1. Kiểm tra thuật toán hiện bao phủ hai bản tuần tự. Đối chiếu bản song song chờ giao diện của TV1.
- Commit/issue liên quan: Project 2 — `ee979c5` (`test(p2): verify sequential sieve variants`)

### 7
- Thời gian: 02–03/12/2026
- Người sử dụng: Trần Quang Hiển (TV2)
- Công cụ/mô hình: Codex
- Mục đích: Xây dựng công cụ benchmark Project 2 và đo ba phiên bản sàng trên cùng phạm vi thời gian.
- Prompt hoặc tóm tắt prompt: Viết script đo với ít nhất 3 giá trị `N`, nhiều kích thước segment, số luồng và lịch phân công. Mỗi cấu hình chạy ít nhất 5 lượt, lưu median và độ phân tán. Dùng bản phân đoạn tuần tự cùng `N` và segment làm mốc tính speedup cho bản song song.
- Kết quả: Thêm `benchmark_sieve.cpp` dùng `std::chrono::steady_clock` và ba script PowerShell `benchmark_sieve.ps1`, `summarize_sieve.ps1`, `plot_sieve.ps1`. Bộ số liệu bàn giao gồm `benchmark_dynamic_raw.csv`, `benchmark_dynamic_summary.csv` và `benchmark_notes.md` trong `project2_segmented_sieve/results/`.
- Phần đã sử dụng: Giữ cách chạy lặp và xuất CSV của Project 1, bổ sung lượt khởi động, kiểm tra số lượng nguyên tố và ghi thông tin môi trường. `compute_ms` đo trọn lời gọi hàm đếm. Script tổng hợp tính median, min–max, tỷ số giữa hai bản tuần tự, speedup và efficiency của OpenMP. Mốc speedup là bản phân đoạn tuần tự cùng `N` và segment.
- Chỉnh sửa của nhóm: Tích hợp bản OpenMP của TV1 theo lịch `dynamic` hiện có, với 1, 2, 4 và 8 luồng yêu cầu
- Kiểm chứng: Đợt đầu chạy 60 lượt cho hai bản tuần tự trên nền `ee979c5`, bộ test đạt 14/14. Đợt dùng cho báo cáo đo trên máy TV2 từ nền `600c172`, gồm 240 lượt cho 48 cấu hình ở ba giá trị `N`, với 5 lượt ghi CSV mỗi cấu hình. Số lượng nguyên tố khớp đáp án ở mọi lượt. Sau khi tích hợp OpenMP, bộ test đạt 52/52. Lượt chạy lại để kiểm tra bàn giao tạo 240 dòng số đo, 48 dòng tổng hợp và 10 ảnh PNG. Ảnh `benchmark_compute.png` tạo lại từ CSV dùng cho báo cáo có mã SHA-256 trùng với ảnh ban đầu.
- Commit/issue liên quan: `dcccd9b` (`test(p2): verify all three sieve variants`) và `950211f` (`bench(p2): add reproducible sieve benchmark`) trên nhánh `bench/p2-sieve-integration`.
- PR liên quan: #15 (`bench(p2): add reproducible benchmarks and tests for all three sieve variants`), đã merge ở `8727d92`.

### 8
- Thời gian: 18/12/2026
- Người sử dụng: Trần Quang Hiển (TV2)
- Công cụ: Codex
- Mục đích: Tái lập khảo sát kích thước đoạn và cache ở mục 2.7.2 của báo cáo.
- Tóm tắt yêu cầu: Đo bổ sung quanh dung lượng cache L1, phân tích kết quả, đưa công cụ đo và vẽ vào mã nguồn Project 2, cập nhật README để người khác chạy lại.
- Phần đã sử dụng: Hai script Python `measure_sieve_cache.py` và `plot_sieve_cache.py`, hai CSV gốc, hướng dẫn chạy và ghi chú phương pháp. Script gọi chương trình đo C++ của nhóm, xuất thống kê, hai biểu đồ SVG và dữ liệu TikZ.
- Điều chỉnh khi tích hợp: Tự xác định thư mục dự án, kiểm tra loại lõi, khôi phục cấu hình CPU trước khi chạy OpenMP và lưu riêng lượt đo mới. Giữ nguyên ba thuật toán sàng. Phần nhận xét chỉ suy luận về cache từ thời gian.
- Kiểm chứng: Bộ test C++ đạt 52/52. Đo lại đủ 216 lượt tuần tự và 54 lượt OpenMP với thứ tự cấu hình khớp CSV gốc. Mọi lượt đếm đúng 3.001.134 số nguyên tố. Đã xem hai SVG và kiểm tra SHA-256 của dữ liệu TikZ tạo từ CSV gốc trùng tệp trong báo cáo. Đã thử các trường hợp thiếu lượt, trùng lượt, sai số đếm, thời gian không hợp lệ và ghi đè dữ liệu.

### 9
- Thời gian: 20/12/2026
- Người sử dụng: Nguyễn Thiện Nhân (TV3)
- Công cụ/mô hình: Antigravity
- Mục đích: Mở rộng ma trận benchmark Project 1 thêm cấu hình OpenMP 8 luồng, chạy lại trọn bộ lượt đo thống nhất, vẽ lại biểu đồ và cập nhật phần báo cáo của TV3.
- Prompt hoặc tóm tắt prompt: Cập nhật nhánh `main`, sửa script benchmark/plot Project 1 để bổ sung OpenMP 8 luồng (không sửa mã của thành viên khác), chạy lại toàn bộ lượt đo, xuất kết quả/biểu đồ/nhận xét mới và đồng bộ báo cáo LaTeX.
- Kết quả: Cập nhật `project1_vector_dot/script/benchmark_dot.ps1`, `plot_dot.ps1`, `test_dot.ps1`, bộ số liệu `results/benchmark_raw.csv` (125 lượt), `results/benchmark_summary.csv` (25 cấu hình), `results/benchmark_notes.md`, dòng mô tả ma trận Project 1 trong `README.md` và phần báo cáo của TV3 tại kho `bao-cao-ttss`.
- Phần đã sử dụng: Thêm cấu hình `threads = 8` vào `$configs` trong `benchmark_dot.ps1`, thêm `'OMP 8'` vào thứ tự series trong `plot_dot.ps1`, sửa lỗi lấy mảng phần tử khi `PATH` có nhiều `g++.exe` (`Select-Object -First 1`) trong `test_dot.ps1` và `benchmark_dot.ps1`, cập nhật thuyết minh số đo mới.
- Chỉnh sửa của nhóm: Giữ nguyên toàn bộ mã nguồn C++ của Project 1 và toàn bộ mã/dữ liệu Project 2; chạy lại toàn bộ 125 lượt trong cùng một đợt đo trên máy TV3 (Ryzen 7 170, WinLibs GCC 16.2.0, `-O3 -std=c++17 -fopenmp`, `_OPENMP=202111`) để mốc tuần tự và các mức luồng 1, 2, 4, 8 cùng điều kiện.
- Kiểm chứng: Biên dịch sạch ba tệp thực thi không cảnh báo; chạy `test_dot.ps1` đạt 16/16; chạy trọn bộ `benchmark_dot.ps1` hoàn tất 125/125 lượt khớp sai số `<= 1e-6`; đối chiếu `summarize_dot.ps1` (25 dòng) với `benchmark_raw.csv`; kiểm tra trực quan 3 ảnh PNG xuất bởi `plot_dot.ps1` và kiểm tra trực quan `main.pdf` sau biên dịch XeLaTeX.

## Tuyên bố
Nhóm chịu trách nhiệm về tính đúng đắn, bản quyền, số liệu thực nghiệm và mọi nội dung đã nộp.
