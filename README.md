# Thiết kế và triển khai IP khóa mật mã AXI4-Lite Slave trên FPGA

Đề tài môn **Thiết Kế Hệ Thống Nhúng** — Khoa Điện tử Vi mạch, Bộ môn Điện tử Máy tính, Học viện Kỹ thuật Mật mã.

- **Sinh viên thực hiện:** Nghiêm Quang Khánh (DT070225 - DT7B)
- **Giảng viên hướng dẫn:** Ths. Nguyễn Thanh Ngọc
- **Phần cứng / Công cụ:** Digilent Arty A7-35T (XC7A35T), Vivado & Vitis Unified 2026.1 (luồng SDT)

## Tài liệu & Video Demo

- **Báo cáo PDF:** [Xem báo cáo đầy đủ (PDF)](ThietKeHeThongNhung.pdf)
- **Video Demo (YouTube):** https://youtu.be/2Iv44npkLcE

## Tổng quan hệ thống

- Lõi khóa mật mã `lock_core.vhd` viết bằng VHDL thuần, kiểm tra mã PIN 4 chữ số BCD, đếm số lần nhập sai và tự động khóa tạm trong **5 giây** khi nhập sai **3 lần liên tiếp**.
- Đóng gói thành IP `lock_ip_v1.0` chuẩn **AXI4-Lite Slave** (4 thanh ghi 32-bit, địa chỉ cơ sở `0x44A00000`).
- Tích hợp với vi xử lý mềm **MicroBlaze** và giao tiếp với máy tính qua **USB-UART** (`helloworld.c` trên Vitis Unified 2026.1).

