# Thiết kế PCAM

## 1. Partitioning (phân rã)

- Phân rã theo dữ liệu: tác vụ nhỏ nhất là tính tích `a[i]*b[i]`, với i = 0..N−1. Như vậy có N tác vụ độc lập

## 2. Communication (giao tiếp)

- Các tích `a[i]*b[i]` không phụ thuộc nhau, nên không cần giao tiếp trong lúc tính
- Giao tiếp duy nhất là tính tổng. Chọn cách gom dạng cây tốn O(log p) bước, với p là số thread

## 3. Agglomeration (gom nhóm)

- Gom thành p khối liên tiếp, mỗi khối khoảng N/p phần tử. Mỗi khối cộng dồn tuần tự vào một biến tổng cục bộ

## 4. Mapping (ánh xạ)

- Mỗi khối gán cố định cho một thread sử dụng schedule(static)