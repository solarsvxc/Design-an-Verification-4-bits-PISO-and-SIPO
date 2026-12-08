# Task Plan: 4-bit P2S & S2P Converter — Fixed LSB-First + Full-Custom Sky130 Layout & ASIC Signoff

## Goal
Hoàn thiện thiết kế **4-bit Parallel-to-Serial (`p2s_4bit`)** và **4-bit Serial-to-Parallel (`s2p_4bit`)** tích hợp trong **`converter_top`** theo các quyết định đã chốt:
1. **Cố định duy nhất LSB-first (`LSB_FIRST` loại bỏ hoàn toàn):** Tối giản hóa RTL, testbench Icarus/SV/UVM và script EDA chỉ dùng một kiến trúc LSB-first thống nhất từ Verilog đến transistor.
2. **Full-Custom CMOS Layout toàn bộ `converter_top` trên SkyWater 130nm (`sky130A`, `1.8 V`):** Vẽ schematic Xschem + layout Magic mức transistor cho cả datapath lẫn logic điều khiển (`p2s_4bit`, `s2p_4bit`, `converter_top`) theo dạng **compact core macro**, đạt **Magic DRC = 0**, **Netgen LVS = Match**, kiểm chứng **`ngspice` hậu layout (RC PEX)** trên vector **`4'b1101`** và xuất ảnh chụp **GDSII** (`klayout -b`).
3. **Giữ sẵn luồng Semi-Custom & Phase 5:** Đồng bộ cấu hình Semi-Custom LibreLane + Phase 5 (`Yosys LEC`, `OpenSTA đa góc + SDF`, `Icarus GLS`) cho bản RTL thuần LSB-first (không viết phần benchmark PPA tự động).

## Current Status
- **Current Phase**: Phase B (Nhập thư viện Leaf Cells đã verify & Bổ sung `cmos_nor2`)
- **Overall Status**: In Progress (Phase A hoàn tất 100%; đang thực hiện Phase B trên VM Linux `192.168.1.7`)

---

## Global Constraints
- **RTL (`rtl/*.v`):** Chuẩn IEEE 1364-2001 (Verilog-2001) nghiêm ngặt, chỉ giữ `parameter DATA_WIDTH = 4` (xóa bỏ `LSB_FIRST` khỏi `p2s_4bit`, `s2p_4bit`, `converter_top`), không latch, không FF thừa, tương thích `iverilog -g2001 -Wall` và `Yosys`.
- **Full-Custom (`asic/full_custom/`):** Công nghệ SkyWater 130nm (`sky130_fd_pr__nfet_01v8` / `pfet_01v8`), pitch nguồn chuẩn `4.00 µm` (`VGND` tại `y = 0`, `VPWR` tại `y = 4.00 µm`) cho toàn bộ leaf cells và sub-blocks, bảo đảm well/substrate tap đủ để sạch **Magic DRC = 0** và **Netgen LVS = Match**.
- **Tên cổng `converter_top` đồng nhất giữa RTL, Semi-Custom & Full-Custom:** `clk`, `rst_n`, `loopback_en_i`, `tx_load_i`, `tx_p_data_i[3:0]`, `tx_ready_o`, `tx_serial_valid_o`, `tx_serial_o`, `tx_done_o`, `rx_serial_valid_i`, `rx_serial_i`, `rx_data_ready_o`, `rx_p_data_o[3:0]` (riêng Full-Custom + LVS SPICE có thêm `VPWR`, `VGND`).
- **Môi trường thực thi EDA:** Các bước chạy thật (`iverilog`, `xschem`, `magic`, `netgen`, `ngspice`, `klayout`, `librelane`, `yosys`, `sta`) thực thi trên VM Linux `hrexz@192.168.1.6` (`hpretl/iic-osic-tools:latest`) ngay khi VM được bật.

## Review Focus (5 rủi ro cần khóa bằng kiểm chứng)
1. **Lệch tương đương giữa mạch cổng CMOS tối giản trong Xschem và `rtl/*.v`:** Đặc biệt ở các phương trình tái sử dụng tín hiệu `ready_o` (`active_d = load_i | ~ready_o`, `bit_cnt_d[0] = (~ready_o) & ~bit_cnt_q[0]`, `shift_reg_q` dịch nối tiếp tự xóa về `0` khi hết khung). *(Khóa bằng Yosys LEC giữa RTL và structural/Xschem netlist trước khi vẽ layout lớn)*.
2. **Thứ tự chân `.subckt` không khớp khi ghép phân cấp `bitslice_1bit` / `p2s_4bit` / `s2p_4bit` / `converter_top`:** Magic `ext2spice` dựa vào `port make <idx>` và tên label; lệch 1 chân giữa Xschem `.sym` và Magic làm Netgen LVS lỗi hoặc `ngspice` sai ngầm. *(Khóa bằng `verify_cell.sh` từng cấp phân cấp từ leaf → `p2s_4bit` / `s2p_4bit` → `converter_top`)*.
3. **Đụng chạm rule Sky130 (`met1`/`met2`/`li1`/`poly`/`nwell`) khi nối bus liên hàng trong compact layout:** Đặt nhiều hàng cell sát nhau hoặc định tuyến chéo qua rãnh giữa P2S và S2P dễ sinh lỗi spacing hoặc tap spacing. *(Khóa bằng `drc catchup; drc list count total == 0` trong Magic ở mọi block)*.
4. **Hở bulk (`B`) hoặc sai tỉ lệ P/N trong leaf cell mới (`cmos_nor2`) và FF bất đồng bộ (`cmos_dffr`):** Thiếu nối bulk `VPWR`/`VGND` hoặc crowbar khi reset làm sai dòng rò/mất LVS. *(Khóa bằng `ngspice` pre/post-layout testbench cho `cmos_nor2` và `converter_top.pex.spice`)*.
5. **Thay đổi cổng/tham số RTL (xóa `LSB_FIRST`) làm gãy testbench Core, UVM hoặc script Vivado/ModelSim/LEC/GLS:** *(Khóa bằng cập nhật đồng bộ toàn bộ TB + chạy `iverilog -g2001 -Wall`, `verilator`, `tclsh` / PowerShell AST check)*.

---

## Phase Breakdown

### Phase A: Đơn giản hóa RTL & Verification sang thuần LSB-first + Cập nhật Spec
- [x] **Task A.1 — Cập nhật Đặc tả (`docs/superpowers/specs/2026-12-03-4bit-piso-sipo-design.md`):**
  - Ghi nhận cố định duy nhất LSB-first (loại bỏ `LSB_FIRST` parameter) và bổ sung đặc tả Full-Custom CMOS cho toàn bộ `converter_top` (compact core, DRC=0, LVS=Match, RC PEX `ngspice` `4'b1101`, ảnh GDSII).
- [x] **Task A.2 — Đơn giản hóa RTL (`rtl/p2s_4bit.v`, `rtl/s2p_4bit.v`, `rtl/converter_top.v`):**
  - Xóa `parameter LSB_FIRST`, giữ `DATA_WIDTH = 4`, chỉ giữ logic dịch phải LSB-first (`serial_o = shift_reg_q[0]`, `next_word = {serial_i, shift_reg_q}`).
- [x] **Task A.3 — Đồng bộ toàn bộ Testbench & Script (`tb/verilog/`, `tb/uvm/`, `sim/`):**
  - Cập nhật `tb/verilog/tb_converter_core.v` bỏ `u_dut_msb` (chỉ kiểm `converter_top` LSB-first với đủ 5 Test Suites & `4'b1101`), cập nhật `sim/icarus/signals.gtkw`.
  - Cập nhật `tb/uvm/*` (`conv_env_cfg.svh`, `p2s_driver.svh`, `p2s_monitor.svh`, `s2p_driver.svh`, `s2p_monitor.svh`, `conv_scoreboard.svh`, `tb_top_uvm.sv`), `sim/vivado/*.tcl`, `sim/modelsim/*.do` bỏ generic/config `LSB_FIRST`.
- **Status**: completed

---

### Phase B: Nhập thư viện Leaf Cells đã verify & Bổ sung `cmos_nor2` (`asic/full_custom/`)
- [ ] **Task B.1 — Chuyển hạ tầng & các cell đã kiểm chứng từ nhánh `feat/piso-sipo-sky130`:**
  - Mang sang `asic/full_custom/`: `scripts/verify_cell.sh` (kèm bản vá `GEN_TCL` tuyệt đối từ `stash@{0}`), `magic/magic_common.tcl`, `spice/.spiceinit`.
  - Mang sang các leaf cells + `bitslice_1bit` đã sạch DRC/LVS:
    - `cmos_inv` (`A Y VPWR VGND`, $W=2.20\,\mu\text{m}$)
    - `cmos_nand2` (`A B Y VPWR VGND`, $W=3.00\,\mu\text{m}$)
    - `cmos_tri_inv` (`A EN ENB Y VPWR VGND`, $W=3.40\,\mu\text{m}$)
    - `cmos_mux2` (`D0 D1 S Y VPWR VGND`, $W=11.20\,\mu\text{m}$)
    - `cmos_dffr` (`CLK RST_N D Q VPWR VGND`, $W=28.40\,\mu\text{m}$)
    - `bitslice_1bit` (`clk rst_n sel_i in0_i in1_i q_o VPWR VGND`, $W=39.60\,\mu\text{m}$)
  - Mang sang `spice/tb_cmos_{inv,mux2,dffr}.spice` và `spice/tb_bitslice_1bit.spice`.
- [ ] **Task B.2 — Thiết kế leaf cell bổ sung `cmos_nor2` (`A B Y VPWR VGND`):**
  - Tạo `asic/full_custom/xschem/cmos_nor2.{sch,sym}` (2 PMOS nối tiếp $W=1.50\,\mu\text{m}$ / $L=0.15\,\mu\text{m}$ + 2 NMOS song song $W=0.50\,\mu\text{m}$ / $L=0.15\,\mu\text{m}$).
  - Tạo `asic/full_custom/magic/gen_cmos_nor2.tcl` theo đúng pitch `4.00 µm` (`draw_cell_frame`, `draw_cmos_chain`) và `spice/tb_cmos_nor2.spice` kiểm tra truth table + delay pre/post-layout.
- **Status**: in_progress

---

### Phase C: Thiết kế Full-Custom `p2s_4bit`, `s2p_4bit` & Top `converter_top` (`asic/full_custom/`)
- [ ] **Task C.1 — Full-Custom `p2s_4bit` (`clk rst_n load_i p_data_i[3:0] ready_o serial_valid_o serial_o done_o VPWR VGND`):**
  - Xschem (`p2s_4bit.{sch,sym}`): 4 × `bitslice_1bit` (`shift_reg_q[3:0]`) + 3 × `cmos_dffr` (`active_q`, `bit_cnt_q[1:0]`) + logic điều khiển dùng `cmos_inv`, `cmos_nand2`, `cmos_nor2` (`cnt_eq_3`, `done_o`, `ready_o`, `do_load`, `active_d`, `bit_cnt_d[1:0]`).
  - Magic (`gen_p2s_4bit.tcl`): xếp gọn 2 hàng `4.00 µm` (Hàng 1: 4 × `bitslice_1bit` datapath; Hàng 2: 3 × `cmos_dffr` + control gates) kết nối trên `met2`/`met3`, chạy `verify_and_export_cell`.
- [ ] **Task C.2 — Full-Custom `s2p_4bit` (`clk rst_n serial_valid_i serial_i data_ready_o p_data_o[3:0] VPWR VGND`):**
  - Xschem (`s2p_4bit.{sch,sym}`): 3 × `bitslice_1bit` (`shift_reg_q[2:0]`) + 4 × `bitslice_1bit` (`p_data_q[3:0]` hold register với `sel = data_ready_d`) + 3 × `cmos_dffr` (`bit_cnt_q[1:0]`, `data_ready_q`) + logic tăng bộ đếm & phát hiện `cnt == 3 && serial_valid_i`.
  - Magic (`gen_s2p_4bit.tcl`): xếp gọn 2 hàng `4.00 µm` (Hàng 1: `shift_reg[2:0]` + `bit_cnt[1:0]` + `data_ready_q` + gates; Hàng 2: 4 × `bitslice_1bit` output hold register), chạy `verify_and_export_cell`.
- [ ] **Task C.3 — Full-Custom Top `converter_top` (toàn bộ hệ thống 15 ports: 13 tín hiệu + `VPWR`/`VGND`):**
  - Xschem (`converter_top.sch`): ghép `u_p2s` (`p2s_4bit`), `u_s2p` (`s2p_4bit`) và 2 × `cmos_mux2` (`loopback_en_i`).
  - Magic (`gen_converter_top.tcl`): đặt `u_p2s`, `u_s2p` và 2 × `cmos_mux2` theo layout compact, đi dây `met2`/`met3` nối chung `clk`, `rst_n`, `VPWR`, `VGND` và loopback MUX; gắn đầy đủ pin labels ở top-level; xuất `converter_top.gds`, `converter_top.lvs.spice`, `converter_top.pex.spice`.
- **Status**: pending

---

### Phase D: Signoff Full-Custom (`ngspice` + GDSII Image), Chạy VM & Nghiệm thu
- [ ] **Task D.1 — Testbench SPICE hậu layout cho `converter_top` (`asic/full_custom/spice/tb_fc_converter_top_post.spice`):**
  - Mô phỏng `converter_top.pex.spice` (bao gồm RC ký sinh thực tế) tại `tt 25C 1.80V`, `100 MHz`, tải `10 fF` trên tất cả ngõ ra:
    - Kiểm reset bất đồng bộ (`tx_ready_o == 1`, `rx_data_ready_o == 0`, `rx_p_data_o == 4'b0000`).
    - Kiểm truyền loopback từ mẫu **`4'b1101`**: xác minh bit nối tiếp `tx_serial_o` xuất đúng thứ tự `1 -> 0 -> 1 -> 1`, `tx_done_o` bật đúng chu kỳ thứ 4, `rx_data_ready_o` bật 1 chu kỳ ở chu kỳ kế tiếp và `rx_p_data_o == 4'b1101`.
    - Kiểm chế độ độc lập `loopback_en_i = 0` và recover sau mid-frame reset.
- [ ] **Task D.2 — Script xuất ảnh GDSII (`asic/full_custom/scripts/render_gds.sh`) & Runner tổng hợp (`sim/asic/run_vm_asic.ps1` / `.sh`):**
  - Dùng `klayout -b` (headless) xuất ảnh PNG layout của `converter_top.gds` (và `bitslice_1bit.gds`) lưu vào `docs/report/images/`.
  - Mở rộng `sim/asic/run_vm_asic.ps1` / `.sh` thêm `-Stage full_custom` (chạy trọn `verify_cell.sh` từ leaf → `converter_top` + `ngspice` + `render_gds.sh` và kéo kết quả về Windows).
- [ ] **Task D.3 — Kiểm tra tĩnh trước khi bật VM & Chạy thực tế trên VM Linux (`hrexz@192.168.1.6`):**
  - Chạy ngay kiểm tra tĩnh cục bộ (RTL/TB/UVM/Tcl/Bash/Python/SPICE port order).
  - *[Chờ bật VM Linux `192.168.1.6`]* Chạy thực tế toàn bộ: Core Icarus (`100% PASS`) + Full-Custom (`DRC=0`, `LVS=Match`, `ngspice PASS`, ảnh GDSII) + Semi-Custom & Phase 5 (`LibreLane`, `LEC`, `OpenSTA+SDF`, `GLS`).
- [ ] **Task D.4 — Cập nhật tài liệu (`docs/README.md`) & Đóng nhật ký `.planning/progress.md`:**
  - Cập nhật kiến trúc thuần LSB-first, cấu trúc transistor/layout Full-Custom `converter_top`, hướng dẫn chạy và kết quả signoff thực tế.
- **Status**: pending
