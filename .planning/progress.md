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

---

## Session Log: 2026-12-04 03:14 – 03:18 (+07:00) — Branch Setup & Phase 2 Complete
- **Actions Completed**:
  - Lưu trữ an toàn các file nháp `asic/full_custom` trên nhánh `feat/piso-sipo-sky130` vào `git stash` và tách nhánh sạch `feat/p2s-s2p-core` từ commit gốc `b82cd00`.
  - Commit baseline đặc tả + `.planning/` (`65701a3`).
  - Hoàn thành toàn bộ **Phase 2 (`rtl/`)**:
    - `rtl/p2s_4bit.v` (7 FF cho cấu hình 4-bit, `do_load = load_i && ready_o`, 0-bubble back-to-back, chuẩn IEEE 1364-2001).
    - `rtl/s2p_4bit.v` (10 FF cho cấu hình 4-bit: 3 FF dịch tạm + 4 FF giữ ngõ ra + 2 FF đếm + 1 FF `data_ready_q`, không dư FF hằng số).
    - `rtl/converter_top.v` (ghép `u_p2s` và `u_s2p` với MUX `loopback_en_i`).
- **Verification & Test Outcomes**:
  - Chạy trên VM Linux (`hrexz@192.168.1.6`, `hpretl/iic-osic-tools:latest`):
    - `iverilog -g2001 -Wall -s converter_top` -> **0 warnings, 0 errors**.
    - `verilator --lint-only -Wall` qua đủ 6 tổ hợp `DATA_WIDTH = {2, 4, 8} x LSB_FIRST = {0, 1}` -> **0 warnings**.
    - `yosys` `hierarchy -check -top converter_top; proc; opt; stat` -> **17 DFF tổng hợp sạch**, không latch ẩn, không FF hằng.
- **Blockers / Issues Encountered**:
  - None.
- **Immediate Next Action**:
  - Triển khai **Phase 3**: viết `tb/verilog/tb_converter_core.v`, `sim/icarus/run_icarus.ps1`, `sim/icarus/run_icarus.sh`, `sim/icarus/signals.gtkw`, chạy `iverilog -g2001 -Wall` + `vvp` trên VM và kéo `sim/icarus/converter_core.vcd` về máy.

---

## Session Log: 2026-12-04 03:20 – 03:27 (+07:00) — Phase 3 Complete
- **Actions Completed**:
  - Xây dựng `tb/verilog/tb_converter_core.v` thuần IEEE 1364-2001 với monitor bất biến liên tục + đủ 5 Test Suites và 5 tình huống biên (*Review Focus* #1..#5) chạy song song trên `u_dut_lsb` (`LSB_FIRST=1`) và `u_dut_msb` (`LSB_FIRST=0`).
  - Tạo `sim/icarus/run_icarus.ps1`, `sim/icarus/run_icarus.sh` và `sim/icarus/signals.gtkw` (chia sẵn 4 nhóm tín hiệu phân tích *bit alignment*).
  - Chạy thực tế `bash sim/icarus/run_icarus.sh` trên VM Linux (`hrexz@192.168.1.6`, `Icarus Verilog 14.0`) và kéo file sóng thật `sim/icarus/converter_core.vcd` (`167 KB`) về Windows.
- **Verification & Test Outcomes**:
  - `iverilog -g2001 -Wall` -> **0 warnings, 0 errors**.
  - `vvp sim/icarus/converter_core.vvp` -> **`TOTAL CHECKS = 1840 | PASS = 1840 | FAIL = 0 | RESULT: PASS`**.
  - Parse kiểm tra `run_icarus.ps1` bằng PowerShell AST Parser -> **`PS1_SYNTAX_OK`**.
  - Kiểm tra tự động `signals.gtkw` đối chiếu `$scope`/`$var` trong `converter_core.vcd` -> **`19/19` tín hiệu khớp 100%**, `0` từ khóa SystemVerilog lọt vào các file `.v` Tầng 1.
- **Blockers / Issues Encountered**:
  - None.
- **Immediate Next Action**:
  - Dừng tại mốc hoàn thành **Phase 3** theo yêu cầu của người dùng. Khi tiếp tục dự án, bắt đầu từ **Phase 4: Kiểm chứng Tầng 2 — Bonus SVA & UVM 1.2 (`tb/common/converter_if.sv`, `tb/uvm/*`)**.

---

## Session Log: 2026-12-04 08:30 – 08:42 (+07:00) — Phase 4 Complete
- **Actions Completed**:
  - Xây dựng `tb/common/converter_if.sv` gồm `drv_cb`, `mon_cb`, `apply_reset`, `set_loopback`, `wait_idle` và đủ 6 nhóm SVA (`ENABLE_SVA`).
  - Xây dựng trọn bộ 16 file môi trường UVM 1.2 tại `tb/uvm/` (`conv_pkg.sv`, `conv_env_cfg.svh`, `p2s_*`, `s2p_*`, `conv_scoreboard.svh`, `conv_coverage.svh`, `conv_env.svh`, `conv_sequences.svh`, `conv_tests.svh`, `tb_top_uvm.sv`).
- **Verification & Test Outcomes**:
  - Chạy mô phỏng nhị phân `Verilator 5.054 --binary --timing --assert -DENABLE_SVA` trên `converter_if.sv` + `converter_top.v` -> **`SVA_IF_SIM_PASS rx=1101` (`0` lỗi SVA)**.
  - Chạy elaborate & kiểm tra kiểu đầy đủ `Verilator 5.054` kèm thư viện UVM (`/foss/tools/verilator/share/uvm/uvm_pkg_nodpi.svh`) trên `conv_pkg.sv` + `tb_top_uvm.sv` cho cả `LSB_FIRST=1` và `LSB_FIRST=0` -> **`UVM_ELAB_OK LSB_FIRST=1` & `UVM_ELAB_OK LSB_FIRST=0` (`0` errors)**.
- **Blockers / Issues Encountered**:
  - Sửa lỗi gán biến `output` bên trong `fork ... join_any` tại `s2p_driver.svh` theo chuẩn IEEE 1800-2023 §13.2.2.
- **Immediate Next Action**:
  - Triển khai **Phase 5**: tạo `constraints/converter_top.xdc`, `sim/vivado/{synth_impl.tcl, run_sim_core.tcl, run_sim_uvm.tcl}` và `sim/modelsim/{run_core.do, run_uvm.do}`.

---

## Session Log: 2026-12-04 08:42 – 08:45 (+07:00) — Phase 5 Complete
- **Actions Completed**:
  - Tạo `constraints/converter_top.xdc` gán đủ 19 cổng (`W5` 100 MHz + 18 chân `LVCMOS33` Basys3 `xc7a35tcpg236-1`) kèm `CFGBVS`/`CONFIG_VOLTAGE` và ràng buộc `input/output delay`.
  - Tạo `sim/vivado/synth_impl.tcl`, `sim/vivado/run_sim_core.tcl`, `sim/vivado/run_sim_uvm.tcl`.
  - Tạo `sim/modelsim/run_core.do` và `sim/modelsim/run_uvm.do`.
- **Verification & Test Outcomes**:
  - Kiểm tra cú pháp Tcl (`info complete` + rà soát dấu ngoặc vuông không escape) bằng `tclsh` trên cả 6 file `.xdc`/`.tcl`/`.do` -> **`TCL_SYNTAX_OK` 6/6 file**.
  - Tổng hợp thử nghiệm kiến trúc Artix-7 bằng `yosys synth_xilinx -family xc7 -top converter_top` -> **`17 FDCE`, `14 LUT`, `1 BUFG`, `10 IBUF`, `9 OBUF` (`0` warnings/errors)**.
- **Blockers / Issues Encountered**:
  - Phát hiện và sửa `echo "[PASS]"` thành `echo "\[PASS\]"` trong `sim/modelsim/run_uvm.do`.
- **Immediate Next Action**:
  - Hoàn thành **Phase 6**: biên soạn `docs/README.md` và chạy kiểm tra nghiệm thu toàn cục toàn dự án.

---

## Session Log: 2026-12-04 08:45 – 08:49 (+07:00) — Phase 6 Complete (Project Done)
- **Actions Completed**:
  - Biên soạn đầy đủ `docs/README.md` (sơ đồ khối Mermaid, cơ sở lý thuyết CMOS MUX2 + DFF & bất đẳng thức setup/hold theo *Weste & Harris Ch. 1–4*, phân tích căn chỉnh bit `4'b1101` trên GTKWave, hướng dẫn cài nhanh `iverilog`/`gtkwave` trên Windows và bảng lệnh thực thi Tầng 1 & Tầng 2 + bảng ánh xạ 19 chân Basys3).
  - Chạy kiểm tra nghiệm thu tự động toàn dự án (33/33 file đặc tả).
- **Verification & Test Outcomes**:
  - `STATIC_ACCEPTANCE_AUDIT_PASS`: Đủ `33/33` file không rỗng, cân bằng 100% cặp khóa cấu trúc (`module`, `interface`, `package`, `class`, `clocking`, `property`, `covergroup`), `15/15` thứ tự `` `include `` trong `conv_pkg.sv`, không biên dịch trực tiếp `.svh` trong script EDA, `19/19` chân FPGA Basys3 duy nhất khớp toàn bộ cổng `converter_top`, `0` từ khóa SystemVerilog lọt vào file `.v` Tầng 1.
- **Blockers / Issues Encountered**:
  - None.
- **Immediate Next Action**:
  - Toàn bộ 6 Phase trong `.planning/task_plan.md` đã hoàn thành 100% và sẵn sàng nghiệm thu / nộp bài.
