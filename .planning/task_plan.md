# Task Plan: 4-bit P2S & S2P Converter (2-Tier Core + Bonus)

## Goal
Xây dựng hoàn chỉnh bộ chuyển đổi dữ liệu đồng bộ **4-bit Parallel-to-Serial (`p2s_4bit`)** và **4-bit Serial-to-Parallel (`s2p_4bit`)** tích hợp trong **`converter_top`** theo kiến trúc 2 tầng:
1. **Tầng 1 — Core (Chuẩn đề tài VLSI-1):** RTL & Testbench **Verilog-2001 thuần** chạy trực tiếp trên **Icarus Verilog (`iverilog -g2001 -Wall` / `vvp`) + GTKWave**, kiểm chứng từ mẫu **`4'b1101`** + vét cạn `4'h0..4'hF`, kèm phân tích *bit alignment & clock synchronization* theo *Weste & Harris (4th Ed., Ch. 1–4)*.
2. **Tầng 2 — Bonus (Điểm cộng nâng cao):** Tái sử dụng 100% RTL của Tầng 1 để kiểm chứng tự động bằng **SVA + UVM 1.2** (đạt 100% functional coverage trong `conv_full_cov_test`) và luồng tổng hợp timing **FPGA Vivado Artix-7 Basys3 / ModelSim-Questa**.

**Spec tham chiếu:** `docs/superpowers/specs/2026-12-03-4bit-piso-sipo-design.md`

## Current Status
- **Current Phase**: Completed (Hoàn thành trọn vẹn toàn bộ Phase 1 → Phase 8 bao gồm ASIC Sky130 RTL-to-GDSII + LEC + Multi-Corner OpenSTA/SDF + GLS)
- **Overall Status**: Completed & Signoff Verified (100% PASS trên tất cả Front-End, FPGA và Back-End SkyWater 130nm gates)

---

## Global Constraints
- **Chuẩn RTL & Core TB (Tầng 1):** IEEE 1364-2001 nghiêm ngặt (`.v`), chỉ dùng `reg`/`wire`, `function integer clog2` nội bộ (cấm dùng `$clog2`, `logic`, `interface`, `$urandom` trong Tầng 1), sạch cảnh báo `iverilog -g2001 -Wall` và Vivado `Synth 8-3332`.
- **Chuẩn SV & UVM (Tầng 2):** IEEE 1800-2017 + UVM 1.2; các class thành phần đặt đuôi `.svh` và chỉ include qua `tb/uvm/conv_pkg.sv`; chỉ biên dịch `conv_pkg.sv` và `tb_top_uvm.sv`.
- **Reset & Clock:** Đơn miền xung nhịp `posedge clk` (100 MHz / `10 ns` trong mô phỏng và XDC); reset bất đồng bộ mức thấp `rst_n == 0`.
- **Tham số hóa:** `DATA_WIDTH = 4` (hỗ trợ `>= 2`), `LSB_FIRST = 1` (UART-style mặc định) và `LSB_FIRST = 0` (SPI-style).

## Review Focus (5 tình huống biên bắt buộc phải có test khóa chặt)
1. **Giữ `tx_load_i = 1` khi `tx_ready_o == 0`:** `p2s_4bit` tuyệt đối không ghi đè thanh ghi đang dịch ở các chu kỳ bit `0..2`; chỉ chốt từ kế tiếp tại cạnh lên kết thúc bit thứ 4 (`tx_ready_o == 1`). *(Kiểm ở Phase 3 Suite 3 & Phase 4 `conv_back2back_test` + SVA #1)*.
2. **Reset bất đồng bộ ngay sau bit thứ 3 (trước khi kịp bật `rx_data_ready_o`):** `s2p_4bit` phải xóa `bit_cnt_q` về `0`, không phát xung giả `rx_data_ready_o`, và từ `4'b1101` nạp mới sau reset không bị ghép nhầm các bit cũ gây trượt khung (*frame slip*). *(Kiểm ở Phase 3 Suite 5 & Phase 4 `conv_loopback_reset_test`)*.
3. **`rx_serial_valid_i` hạ về `0` ngay sau bit thứ 4:** `rx_data_ready_o` chỉ được bật đúng **1 chu kỳ** rồi tự hạ về `0` (không bị kẹt ở mức `1` khi `serial_valid_i == 0`), trong khi `rx_p_data_o` vẫn giữ nguyên từ vừa chốt. *(Kiểm ở Phase 3 Suite 1/4 & Phase 4 SVA #5)*.
4. **Từ dữ liệu bất đối xứng `4'b1101` vs `4'b1011` trên cả `LSB_FIRST = 1` và `LSB_FIRST = 0`:** Bắt lỗi đảo ngược thứ tự bit (`MSB` ↔ `LSB`) giữa P2S và S2P. *(Kiểm song song trên 2 instance ở Phase 3 Suite 1 & Phase 4 lượt chạy `LSB_FIRST=0/1`)*.
5. **Đổi `loopback_en_i` từ `1` sang `0` giữa hai pha test:** Phải chờ cả `tx_serial_valid_o == 0` và chu kỳ chốt `rx_data_ready_o` hoàn tất trước khi gạt `loopback_en_i`, tránh cắt cụt bit thứ 4 làm lệch bộ đếm `bit_cnt_q` của S2P. *(Kiểm ở Phase 3 Suite 4 & Phase 4 `conv_full_cov_test`)*.

---

## Phase Breakdown

### Phase 1: Khảo sát yêu cầu, Rà soát & Chuẩn hóa Đặc tả
- [x] Rà soát đặc tả ban đầu, phát hiện và sửa 10 vấn đề về timing diagram, multi-driver `rst_n`, wildcard UVM `.svh`, `LSB_FIRST`, drain time, SVA `xsim` và FF thừa.
- [x] Đối chiếu định hướng đề tài môn học (`iverilog` + `gtkwave`, *Weste & Harris Ch. 1–4*, `load_i`, `data_ready_o`, mẫu `4'b1101`) và tái cấu trúc đặc tả sang kiến trúc **2 tầng (Core + Bonus)**.
- [x] Khởi tạo bộ 3 file quản lý kế hoạch bền vững (`.planning/task_plan.md`, `.planning/findings.md`, `.planning/progress.md`).
- **Status**: completed

---

### Phase 2: Thiết kế RTL Verilog-2001 dùng chung (`rtl/`)
- [x] **Task 2.1 — Xây dựng `rtl/p2s_4bit.v`:**
  - **Signature:** `module p2s_4bit #(parameter DATA_WIDTH = 4, parameter LSB_FIRST = 1) (input wire clk, input wire rst_n, input wire load_i, input wire [DATA_WIDTH-1:0] p_data_i, output wire ready_o, output wire serial_valid_o, output wire serial_o, output wire done_o);`
  - **Chi tiết cố định:** Dùng `function integer clog2`, `localparam LAST_BIT = DATA_WIDTH - 1`, thanh ghi đơn `shift_reg_q[DATA_WIDTH-1:0]`, `do_load = load_i && ready_o`, `ready_o = ~active_q || (bit_cnt_q == LAST_BIT)`, `done_o = active_q && (bit_cnt_q == LAST_BIT)`, `serial_o = LSB_FIRST ? shift_reg_q[0] : shift_reg_q[DATA_WIDTH-1]`, xóa `shift_reg_q` về `0` khi hết khung mà `load_i == 0`.
- [x] **Task 2.2 — Xây dựng `rtl/s2p_4bit.v`:**
  - **Signature:** `module s2p_4bit #(parameter DATA_WIDTH = 4, parameter LSB_FIRST = 1) (input wire clk, input wire rst_n, input wire serial_valid_i, input wire serial_i, output wire data_ready_o, output wire [DATA_WIDTH-1:0] p_data_o);`
  - **Chi tiết cố định:** Dùng `shift_reg_q[DATA_WIDTH-2:0]` (`DATA_WIDTH - 1` FF), `next_word = LSB_FIRST ? {serial_i, shift_reg_q} : {shift_reg_q, serial_i}`, mặc định `data_ready_q <= 1'b0` mỗi chu kỳ, chốt `p_data_q <= next_word` và `data_ready_q <= 1'b1` khi `serial_valid_i && (bit_cnt_q == LAST_BIT)`.
- [x] **Task 2.3 — Xây dựng `rtl/converter_top.v`:**
  - **Signature:** `module converter_top #(parameter DATA_WIDTH = 4, parameter LSB_FIRST = 1) (input wire clk, input wire rst_n, input wire loopback_en_i, input wire tx_load_i, input wire [DATA_WIDTH-1:0] tx_p_data_i, output wire tx_ready_o, output wire tx_serial_valid_o, output wire tx_serial_o, output wire tx_done_o, input wire rx_serial_valid_i, input wire rx_serial_i, output wire rx_data_ready_o, output wire [DATA_WIDTH-1:0] rx_p_data_o);`
  - **Chi tiết cố định:** Ghép `u_p2s` và `u_s2p`; MUX đầu vào `u_s2p` chọn `tx_serial_valid_o`/`tx_serial_o` khi `loopback_en_i == 1'b1`, ngược lại chọn `rx_serial_valid_i`/`rx_serial_i`.
- **Status**: completed

---

### Phase 3: Kiểm chứng Tầng 1 — Core Icarus Verilog & GTKWave (`tb/verilog/`, `sim/icarus/`)
- [x] **Task 3.1 — Viết Testbench tự kiểm `tb/verilog/tb_converter_core.v`:**
  - Thuần IEEE 1364-2001, khởi tạo đồng thời `u_dut_lsb` (`LSB_FIRST=1`) và `u_dut_msb` (`LSB_FIRST=0`), chu kỳ clock `10 ns`.
  - Cài đặt đủ 5 Test Suites + khóa đủ 5 ca biên ở mục *Review Focus*:
    1. **Suite 1 — Directed `4'b1101`:** Nạp `4'b1101`, in bảng chu kỳ (`Cycle`, `tx_load_i`, `tx_ready_o`, `tx_serial_valid_o`, `tx_serial_o`, `tx_done_o`, `rx_data_ready_o`, `rx_p_data_o`), xác nhận `rx_data_ready_o` bật đúng 1 chu kỳ ở chu kỳ thứ 5 sau cạnh nạp và giữ ổn định `rx_p_data_o == 4'b1101`.
    2. **Suite 2 — Exhaustive `4'h0..4'hF`:** Quét đủ 16 giá trị trên cả 2 chế độ `LSB_FIRST=1/0`.
    3. **Suite 3 — 0-Bubble Back-to-Back:** Giữ `tx_load_i = 1` xuyên suốt chuỗi 16 từ (gồm `4'b1101 -> 4'b0110 -> 4'b1010`), chứng minh không mất bit `b3` và đạt đúng 4 chu kỳ/từ.
    4. **Suite 4 — Independent Full-Duplex & Bit-Gap (`loopback_en_i = 0`):** Chờ rảnh rồi gạt `loopback_en_i = 0`; phát đồng thời P2S và chuỗi S2P có `rx_serial_valid_i = 0` kéo dài 1–3 chu kỳ giữa các bit và sau bit thứ 4.
    5. **Suite 5 — Mid-Frame Reset Recovery:** Kéo `rst_n = 0` ngay sau bit thứ 3 của một khung dở, kiểm tra không có xung giả `rx_data_ready_o`, giải phóng reset và truyền lại `4'b1101` chuẩn xác.
  - Xuất `sim/icarus/converter_core.vcd` và báo tổng kết `TOTAL CHECKS / PASS / FAIL` (`$finish(1)` nếu `fail_count > 0`).
- [x] **Task 3.2 — Tạo Script Icarus Verilog & Cấu hình sóng GTKWave (`sim/icarus/`):**
  - Tạo `sim/icarus/run_icarus.ps1` (PowerShell) và `sim/icarus/run_icarus.sh` (Bash) biên dịch với `iverilog -g2001 -Wall`, chạy `vvp`, hỗ trợ cờ `-Wave` / `--wave` mở GTKWave.
  - Tạo `sim/icarus/signals.gtkw` chia sẵn 4 nhóm tín hiệu của `u_dut_lsb` và `u_dut_msb` phục vụ chụp hình báo cáo phân tích *bit alignment*.
- **Status**: completed

---

### Phase 4: Kiểm chứng Tầng 2 — Bonus SVA & UVM 1.2 (`tb/common/`, `tb/uvm/`)
- [x] **Task 4.1 — Xây dựng `tb/common/converter_if.sv`:**
  - Cổng `converter_if #(parameter int DATA_WIDTH = 4) (input logic clk)`, nội bộ `logic rst_n`, task `apply_reset(int unsigned num_cycles = 2)`.
  - Khai báo `drv_cb` (`default input #1step output #1ns`) và `mon_cb` (`default input #1step`).
  - Cài đặt đủ 6 nhóm `assert property` bọc trong `` `ifdef ENABLE_SVA `` (tương thích `xsim`, ModelSim SE, Questa).
- [x] **Task 4.2 — Xây dựng UVM Config, Sequence Items & Agents (`tb/uvm/*.svh`):**
  - Tạo `conv_env_cfg.svh`, `p2s_seq_item.svh`, `p2s_driver.svh`, `p2s_monitor.svh`, `p2s_agent.svh`, `s2p_seq_item.svh`, `s2p_driver.svh`, `s2p_monitor.svh`, `s2p_agent.svh`.
  - Đảm bảo cả 2 driver đều giám sát `!vif.rst_n` để hạ `tx_load_i`/`rx_serial_valid_i` về `0` và gọi `item_done()` an toàn không treo sequencer khi tiêm reset giữa khung.
- [x] **Task 4.3 — Xây dựng Scoreboard, Coverage, Env, Sequences, 5 Tests & Top (`tb/uvm/`):**
  - Tạo `conv_scoreboard.svh` (3 luồng kiểm tra + xóa queue khi `!vif.rst_n` + kiểm tra queue rỗng tại `check_phase`), `conv_coverage.svh` (nhận `p2s_monitor.ap_in`, `s2p_monitor.ap_in`, `s2p_monitor.ap_out`), `conv_env.svh`, `conv_sequences.svh`, `conv_tests.svh` (`100ns` drain time; 5 tests gồm `conv_sanity_test`, `conv_back2back_test`, `conv_random_indep_test`, `conv_loopback_reset_test`, `conv_full_cov_test`), `conv_pkg.sv` và `tb_top_uvm.sv` (`parameter bit LSB_FIRST = 1`).
- **Status**: completed

---

### Phase 5: Kịch bản EDA Vivado / ModelSim & Ràng buộc FPGA (`constraints/`, `sim/vivado/`, `sim/modelsim/`)
- [x] **Task 5.1 — Ràng buộc & Tổng hợp Vivado Artix-7 Basys3:**
  - Tạo `constraints/converter_top.xdc` (`create_clock -period 10.000` trên chân `W5` + đủ 18 chân I/O `LVCMOS33` hợp lệ của kit Basys3 `xc7a35tcpg236-1`).
  - Tạo `sim/vivado/synth_impl.tcl` chạy synthesis + implementation và xuất `utilization.rpt`, `timing_summary.rpt`, `drc.rpt`.
- [x] **Task 5.2 — Script mô phỏng Vivado `xsim` & ModelSim/Questa:**
  - Tạo `sim/vivado/run_sim_core.tcl` và `sim/modelsim/run_core.do` (chạy `tb_converter_core.v`).
  - Tạo `sim/vivado/run_sim_uvm.tcl` và `sim/modelsim/run_uvm.do` (biên dịch đúng `conv_pkg.sv` + `tb_top_uvm.sv`, chạy đủ 5 UVM tests cho cả `LSB_FIRST=1` và `LSB_FIRST=0`).
- **Status**: completed

---

### Phase 6: Tài liệu lý thuyết, Hướng dẫn GTKWave & Kiểm tra tĩnh toàn cục (`docs/README.md`)
- [x] **Task 6.1 — Soạn `docs/README.md`:**
  - Sơ đồ khối kiến trúc P2S–S2P, liên hệ lý thuyết CMOS MUX2 + DFF và bất đẳng thức setup/hold (*Weste & Harris Ch. 1–4*), hướng dẫn đọc dạng sóng `4'b1101` trên GTKWave, hướng dẫn cài nhanh Icarus Verilog + GTKWave trên Windows (winget/scoop/installer), và bảng lệnh chạy cho cả Tầng 1 & Tầng 2.
- [x] **Task 6.2 — Kiểm tra chéo & Nghiệm thu tĩnh toàn dự án:**
  - Chạy script kiểm tra tự động đối chiếu khớp 100% tên module/port/parameter, thứ tự `` `include `` trong `conv_pkg.sv`, cân bằng `module`/`endmodule` – `class`/`endclass` – `package`/`endpackage`, không lẫn cú pháp SystemVerilog vào file `.v` Tầng 1 (và chạy thực tế `iverilog`/`vvp`, `Verilator` UVM/SVA, `Yosys synth_xilinx` qua VM Linux).
- **Status**: completed

---

### Phase 7 (ASIC Phase 6 — Physical Design / Back-End SkyWater 130nm RTL-to-GDSII)
- [x] **Task 7.1 — Tạo file ràng buộc thời gian chuẩn ASIC SDC (`asic/constraints/converter_top.sdc`):**
  - Định nghĩa `create_clock -name clk -period 10.000 [get_ports clk]`, `set_clock_uncertainty 0.25`, `set_clock_transition 0.15`, `set_input_delay` (max `2.0 ns`, min `0.5 ns`), `set_output_delay` (max `2.0 ns`, min `0.5 ns`), `set_driving_cell sky130_fd_sc_hd__inv_2`, `set_load 0.03344`, dùng chung cho cả OpenSTA và LibreLane.
- [x] **Task 7.2 — Xây dựng luồng Semi-Custom RTL-to-GDSII (`asic/semi_custom/converter_top/config.json`, `run_librelane.sh`, `check_signoff.py`):**
  - Cấu hình LibreLane/OpenROAD chạy từ `rtl/p2s_4bit.v`, `rtl/s2p_4bit.v`, `rtl/converter_top.v` (`DATA_WIDTH=4, LSB_FIRST=1`) qua đủ các bước: Synthesis → Floorplanning (`DIE_AREA: [0, 0, 85, 85]`, PDN ring/grid) → Placement → CTS → Routing → RC SPEF Extraction → Magic/KLayout DRC → Antenna → Netgen LVS.
  - Tự động lưu `.gds`, `.def`, `.nl.v`, `.pnl.v`, `.spef`, `.lvs.spice`, `metrics.json`, `netgen_lvs.rpt`, `signoff_summary.txt` vào `asic/semi_custom/results/converter_top/`.
- [x] **Task 7.3 — Thực thi & Nghiệm thu Signoff vật lý trên VM Linux (`hrexz@192.168.1.7`, `iic-osic-tools`):**
  - Chạy thực tế qua `.\sim\asic\run_vm_asic.ps1`; xác nhận: `Magic DRC = 0`, `KLayout DRC = 0`, `Netgen LVS = 0` (`Circuits match uniquely`), `Antenna = 0`, `Setup WNS = 0.0000 ns`, `Hold WNS = 0.0000 ns`, `LEC_PASS` (`ABC IC3/PDR Property proved.`), `STA_PASS` cả 3 góc (`tt_025C_1v80`, `ss_100C_1v60`, `ff_n40C_1v95`), `GLS_RESULT: PASS` (`760/760` cho cả Functional & Timing SDF).
- **Status**: completed

---

### Phase 8 (ASIC Phase 5 — Post-Synthesis & Post-PnR Verification: LEC + STA + GLS/SDF)
- [x] **Task 8.1 — Logic Equivalence Check (LEC) (`asic/verify/lec_converter_top.tcl`, `asic/verify/run_lec.sh`):**
  - So sánh tương đương hình thức giữa RTL gốc (`gold`: `p2s_4bit.v` + `s2p_4bit.v` + `converter_top.v`) và Gate-Level Netlist hậu PnR (`gate`: `converter_top.nl.v` + `sky130_fd_sc_hd__tt_025C_1v80.lib`) bằng Yosys (`async2sync`, `dfflegalize`, `miter -equiv`, `setundef -init -zero`, `write_aiger -zinit`) + ABC IC3/PDR (`Property proved.`).
  - Xuất báo cáo `asic/verify/results/lec_converter_top.rpt` (`LEC_PASS`).
- [x] **Task 8.2 — Standalone Static Timing Analysis (OpenSTA) & Xuất SDF (`asic/verify/sta_signoff.tcl`, `asic/verify/run_sta.sh`):**
  - Đọc thư viện Sky130 HD (`tt_025C_1v80`, `ss_100C_1v60`, `ff_n40C_1v95`), `converter_top.nl.v`, `converter_top.spef` (`read_spef`) và `converter_top.sdc`.
  - Báo cáo chi tiết Setup (`max`), Hold (`min`), Clock Skew, Power vào `asic/verify/results/sta_converter_top.rpt`, đạt biên dương cả 3 góc (`+6.2114/+0.3205 ns`, `+4.7255/+0.7074 ns`, `+6.7176/+0.1247 ns`), đồng thời xuất file trễ `asic/verify/results/converter_top.sdf` phục vụ GLS.
- [x] **Task 8.3 — Gate-Level Simulation (GLS) có hậu chú thích SDF (`tb/gls/tb_converter_gls.v`, `asic/verify/run_gls.sh`):**
  - Chạy đủ 5 kịch bản tự kiểm (`4'b1101`, `4'h0..4'hF`, 0-bubble back-to-back, full-duplex + bit-gap, mid-frame async reset) trực tiếp trên Gate-Level Netlist `converter_top.nl.v` + mô hình cell `sky130_fd_sc_hd.v` (chế độ functional `-DFUNCTIONAL` và chế độ timing kèm `$sdf_annotate("converter_top.sdf", u_dut)`).
  - Xuất log `asic/verify/results/gls_func_converter_top.log`, `gls_sdf_converter_top.log` (`760/760 PASS, FAIL = 0`) và dạng sóng `.vcd`.
- [x] **Task 8.4 — Script điều phối Host ↔ VM Linux (`sim/asic/run_vm_asic.ps1`, `sim/asic/run_vm_asic.sh`) & Cập nhật `docs/README.md`:**
  - Tự động dò IP khách VMware (`vmrun getGuestIPAddress`), đồng bộ tự động sang `/home/hrexz/vlsi_work/vlsi-1-core`, chạy tuần tự Phase 6 (RTL-to-GDSII) → Phase 5 (LEC + STA/SDF + GLS), kéo kết quả về Windows và cập nhật bảng kết quả thực tế vào `docs/README.md`.
- **Status**: completed
