# Thiết kế PCAM

## 1. Partitioning (phân rã)

- Tiền xử lý tuần tự: tìm tập số nguyên tố cơ sở `base_primes` trong đoạn `[2, sqrt(N)]` bằng sàng cơ bản (`sieve_basic_primes`)
- Phân rã theo dữ liệu trên miền `[2, N]`: chia miền tìm kiếm thành các đoạn con `[L, R]` độc lập nhau; tác vụ trên mỗi đoạn là đánh dấu bội của các `p` trong `base_primes` (thỏa mãn `p * p <= R`) và đếm các số nguyên tố còn lại

## 2. Communication (giao tiếp)

- Các đoạn `[L, R]` chỉ đọc chung `base_primes` (read-only) và sử dụng mảng đánh dấu `is_prime` cục bộ riêng, nên không cần giao tiếp trong quá trình sàng
- Giao tiếp duy nhất là gom tổng số lượng số nguyên tố `count` từ các thread dạng cây bằng `reduction(+:count)` tốn O(log p) bước, với p là số thread (nếu xuất danh sách `out_primes`, mỗi đoạn lưu vào vùng riêng rồi nối tuần tự theo thứ tự đoạn sau vùng song song)

## 3. Agglomeration (gom nhóm)

- Gom các số liên tiếp thành các segment kích thước `segment_size` (mỗi đoạn `[L, R]` có độ dài tối đa `segment_size`, tổng cộng `ceil((N - 1) / segment_size)` segment)
- Chọn `segment_size` phù hợp với bộ nhớ đệm L1/L2 cache (ví dụ 32 KB – 256 KB) để mảng `is_prime` nằm gọn trong cache, giảm cache miss và tái sử dụng một buffer `is_prime` riêng trên mỗi thread

## 4. Mapping (ánh xạ)

- Ánh xạ các segment lên p thread của OpenMP để xử lý song song
- Do các segment đầu có `R` nhỏ (dừng sớm khi `p * p > R`) nên khối lượng tính toán nhẹ hơn các segment cuối có `R ≈ N`, ưu tiên khảo sát `schedule(dynamic)` và `schedule(guided)` để cân bằng tải, đồng thời đối chiếu với `schedule(static)`
