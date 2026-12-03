# Progress Log & Session History

## Session Log: 2026-12-03 21:36 – 21:51 (+07:00)
- **Actions Completed**:
  - Đọc và rà soát toàn diện bản đặc tả ban đầu `docs/superpowers/specs/2026-12-03-4bit-piso-sipo-design.md`.
  - Phát hiện và cập nhật sửa 10 điểm kỹ thuật (căn lại giản đồ thời gian bị lệch `clk` và `tx_p_ready` bật sớm 1 chu kỳ; chuyển `rst_n` vào nội bộ `converter_if`; đổi các file class UVM sang `.svh`; đồng bộ `LSB_FIRST` từ elaboration parameter; bổ sung drain time `100ns` và `conv_full_cov_test`; chuẩn hóa SVA cho Vivado `xsim`; tối ưu số lượng DFF không dư FF hằng `0`).
- **Verification & Test Outcomes**:
  - Spec self-review: Khớp phương trình trạng thái, giản đồ thời gian và giao diện kiểm chứng.
- **Blockers / Issues Encountered**:
  - None.

---

## Session Log: 2026-12-04 02:49 – 03:02 (+07:00)
- **Actions Completed**:
  - Tiếp nhận định hướng đề tài chính thức của môn học (*4-bit P2S & S2P Converter*, công cụ khuyến nghị **Icarus Verilog + GTKWave**, tham chiếu *Weste & Harris 4th Ed. Ch. 1–4*, mẫu kiểm thử `4'b1101`, tín hiệu `load` và `data_ready`).
  - Kiểm tra công cụ EDA trên máy (`iverilog`, `vvp`, `gtkwave`, `verilator`, `vivado`, `vsim` đều chưa có trên `PATH`).
  - Thống nhất với người dùng phương án **Kiến trúc 2 tầng (Core + Bonus)** và cập nhật hoàn chỉnh lại `docs/superpowers/specs/2026-12-03-4bit-piso-sipo-design.md`.
  - Khởi tạo bộ 3 file kế hoạch theo chuẩn `planning-with-files`:
    - `.planning/task_plan.md`
    - `.planning/findings.md`
    - `.planning/progress.md`
- **Verification & Test Outcomes**:
  - Đối chiếu chéo `docs/superpowers/specs/2026-12-03-4bit-piso-sipo-design.md` với `.planning/task_plan.md`: Bao phủ 100% các khối RTL, Tầng 1 Core (`iverilog` + `gtkwave`), Tầng 2 Bonus (SVA + UVM 1.2 + Vivado/ModelSim), và 5 ca biên *Review Focus*.
- **Blockers / Issues Encountered**:
  - Chưa cài đặt `iverilog` / `gtkwave` trên máy hiện tại (sẽ kèm hướng dẫn cài đặt nhanh trên Windows trong `docs/README.md` và thực hiện kiểm tra tĩnh tự động ở Phase 6).
- **Immediate Next Action**:
  - Chờ người dùng duyệt kế hoạch tại `.planning/task_plan.md`, sau đó bắt đầu thực thi **Phase 2: Thiết kế RTL Verilog-2001 dùng chung (`rtl/p2s_4bit.v`, `rtl/s2p_4bit.v`, `rtl/converter_top.v`)**.
