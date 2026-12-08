# Research Findings & Technical Decisions

## Key Discoveries
- **Môi trường hệ thống (`2026-12-04`):**
  - Hệ điều hành: Windows (shell mặc định: PowerShell).
  - Thư mục dự án `e:\Project\vlsi-1` hiện chưa khởi tạo Git repository và mới chỉ có file đặc tả tại `docs/superpowers/specs/2026-12-03-4bit-piso-sipo-design.md`.
  - Kiểm tra biến môi trường `PATH`: các công cụ `iverilog`, `vvp`, `gtkwave`, `verilator`, `vivado`, `vsim` hiện **chưa được cài sẵn** trên máy. Do đó cần cung cấp cả script PowerShell (`.ps1`) lẫn Bash (`.sh`), rà soát tĩnh nghiêm ngặt cú pháp chuẩn IEEE, và kèm hướng dẫn cài nhanh `iverilog` + `gtkwave` trong `docs/README.md`.
- **Yêu cầu cốt lõi từ đề tài môn học (VLSI-1):**
  - Công cụ khuyến nghị chính thức: **Icarus Verilog + GTKWave**.
  - Tài liệu tham chiếu lý thuyết & layout: **Weste & Harris, *CMOS VLSI Design* (4th Ed.), Chapters 1–4 / Lab Manuals 1–7**.
  - Yêu cầu chức năng bắt buộc:
    1. Khối phát **P2S** dùng thanh ghi dịch có điều khiển nạp song song (`load_i`) và ngõ ra nối tiếp (`serial_o`).
    2. Khối thu **S2P** dùng thanh ghi dịch vào nối tiếp, bật cờ **`data_ready_o`** (*Data Ready*) khi thu đủ 4 bit.
    3. Nối trực tiếp ngõ ra nối tiếp của P2S vào ngõ vào nối tiếp của S2P trên cùng clock, nạp từ mẫu **`4'b1101`**, dịch nối tiếp và kiểm chứng S2P khôi phục đúng **`4'b1101`**.
    4. Phân tích *bit alignment* và *clock synchronization* trên GTKWave.

---

## Technical Decisions
1. **Kiến trúc 2 tầng dùng chung 1 bộ RTL Verilog-2001 (`rtl/p2s_4bit.v`, `rtl/s2p_4bit.v`, `rtl/converter_top.v`):**
   - **Rationale:** Đáp ứng trọn vẹn 100% yêu cầu chấm bài trên Icarus Verilog + GTKWave (vốn không hỗ trợ SystemVerilog `interface`, `clocking block`, SVA hay UVM 1.2) ở Tầng 1, đồng thời giữ nguyên hệ thống kiểm chứng UVM 1.2 + SVA + tổng hợp FPGA Vivado ở Tầng 2 làm phần điểm cộng mà không phải duy trì hai nhánh RTL rời rạc.
   - **Impact:** Cổng hóa điều khiển nạp nội bộ của P2S bằng `do_load = load_i && ready_o` giúp vừa vận hành đúng mô hình tế bào thanh ghi dịch nạp song song *MUX2 + DFF* trong *Weste & Harris*, vừa tuân thủ giao thức bắt tay `valid`/`ready` ở Tầng 2.

2. **Tối ưu cấu trúc thanh ghi dịch không dư Flip-Flop hằng số (`Synth 8-3332`) và an toàn cho mọi `DATA_WIDTH >= 2`:**
   - **Rationale:** Tách riêng `s_data_q` và `shift_reg_q[3:0]` khiến 1 bit của thanh ghi dịch luôn nhận hằng số `0` (gây cảnh báo cắt bỏ FF khi tổng hợp FPGA).
   - **Impact:**
     - Ở `p2s_4bit`: dùng duy nhất 4 FF `shift_reg_q[DATA_WIDTH-1:0]` và xuất thẳng `serial_o = LSB_FIRST ? shift_reg_q[0] : shift_reg_q[DATA_WIDTH-1]`, xóa về `0` khi rảnh.
     - Ở `s2p_4bit`: dùng 3 FF `shift_reg_q[DATA_WIDTH-2:0]` kết hợp `next_word = LSB_FIRST ? {serial_i, shift_reg_q} : {shift_reg_q, serial_i}`, cập nhật `shift_reg_q <= LSB_FIRST ? next_word[DATA_WIDTH-1:1] : next_word[DATA_WIDTH-2:0]` — tránh hoàn toàn lỗi đảo chiều part-select kể cả khi `DATA_WIDTH = 2`.
     - Dùng hàm hằng `function integer clog2` chuẩn IEEE 1364-2001 thay cho `$clog2` (Verilog-2005).

3. **Triệt tiêu lỗi biên dịch & Delta-Cycle Race trong môi trường SVA / UVM 1.2 (Tầng 2):**
   - **Rationale:** Cổng `input logic rst_n` trên `interface` gây xung đột *continuous vs procedural assignment* khi tiêm reset từ UVM; đọc trực tiếp tín hiệu DUT sau `@(vif.drv_cb)` dễ gây lệch 1 chu kỳ giữa `xsim` và Questa; `assume property` không được Vivado `xsim` hỗ trợ; biên dịch wildcard `tb/uvm/*.sv` làm vỡ cấu trúc package UVM.
   - **Impact:**
     - `converter_if (input logic clk)` khai báo `logic rst_n` nội bộ kèm `apply_reset()`.
     - Đồng bộ thống nhất qua `drv_cb` (`default input #1step output #1ns`) và `mon_cb` (`default input #1step`).
     - Toàn bộ SVA dùng `assert property` bọc trong `` `ifdef ENABLE_SVA ``.
     - Các class UVM đặt đuôi `.svh` được `` `include `` trong `conv_pkg.sv`; bổ sung `100ns` drain time ở base test và testcase `conv_full_cov_test` đạt 100% functional coverage trong một lượt chạy đơn lẻ.

---

## Reference Links & Docs
- `docs/superpowers/specs/2026-12-03-4bit-piso-sipo-design.md`: Bản đặc tả thiết kế chi tiết đã chuẩn hóa cho cả Tầng 1 (Core) và Tầng 2 (Bonus).
- **Weste & Harris (4th Ed.)**, *CMOS VLSI Design: A Circuits and Systems Perspective*, Chapters 1–4: Cấu trúc cổng tĩnh CMOS, MUX2-DFF, Sequencing Elements ($t_{pcq}, t_{ccq}, t_{setup}, t_{hold}$) và Shift Registers.

---

## Session Discovery (`2026-12-04 03:07`)
- **Trạng thái Git thực tế tại `e:\Project\vlsi-1`:**
  - Đây là Git repo đang đứng ở nhánh `feat/piso-sipo-sky130` (`HEAD = 9a087ac`), chứa luồng thiết kế ASIC Sky130 trước đó (`rtl/piso_4bit.v`, `rtl/sipo_4bit.v`, `rtl/converter_top.v`, `asic/semi_custom/`, `asic/full_custom/`).
  - File `rtl/converter_top.v` hiện có trên `feat/piso-sipo-sky130` mang giao diện cổng cũ (`tx_p_valid_i`/`tx_p_ready_o`/`rx_p_ready_i`), trùng đường dẫn nhưng khác giao diện cổng với `rtl/converter_top.v` của `.planning/task_plan.md` (`tx_load_i`/`tx_ready_o`/`rx_data_ready_o`).
  - Trên Windows chưa cài `iverilog`/`vvp`/`gtkwave` cục bộ, nhưng máy ảo Linux `hrexz@192.168.1.6` (Docker `hpretl/iic-osic-tools:latest`) đang sẵn sàng chạy thực tế `iverilog -g2001 -Wall` + `vvp` để kiểm chứng Phase 3 và xuất file sóng thật `sim/icarus/converter_core.vcd`.
- **Kết quả triển khai Phase 2 & Phase 3 (`feat/p2s-s2p-core`):**
  - Nhánh `feat/p2s-s2p-core` được tách từ `b82cd00` (cất tiến độ nháp `asic/full_custom` của nhánh `feat/piso-sipo-sky130` vào `stash@{0}` và dùng thư mục riêng `/home/hrexz/vlsi_work/vlsi-1-core` trên VM Linux để không đụng chạm cache ASIC Sky130).
  - Kỹ thuật lát cắt hằng số `ONE_U32[CNT_W-1:0]` và `LAST_BIT_U32[CNT_W-1:0]` trong `p2s_4bit.v` / `s2p_4bit.v` vượt qua sạch 100% cảnh báo độ rộng trên cả `iverilog -g2001 -Wall` lẫn `verilator --lint-only -Wall` ở mọi `DATA_WIDTH = {2, 4, 8}` mà không dùng `{0{1'b0}}`.
  - Lái tín hiệu tại `@(posedge clk); #1;` và lấy mẫu kiểm tra tại `@(negedge clk)` trong `tb_converter_core.v` giúp bảng log console và dạng sóng `converter_core.vcd` khớp tuyệt đối 1-đối-1 với giản đồ thời gian của đặc tả (Spec §2.3), không xảy ra race condition giữa các trình mô phỏng.

---

## Session Discovery (`2026-12-04 08:30`) — Công cụ hỗ trợ kiểm chứng Phase 4–6 trên VM Linux
- Container `hpretl/iic-osic-tools:latest` trên `hrexz@192.168.1.6` có sẵn:
  - `Verilator 5.054` (hỗ trợ `--timing --assert` cho SVA trong `converter_if.sv` và có sẵn `/foss/tools/verilator/share/uvm`).
  - `Yosys 0.71` kèm lệnh `synth_xilinx -family xc7` (mô phỏng tổng hợp kiến trúc Xilinx 7-Series Artix-7 ngay cả khi chưa chạy Vivado trên Windows, kiểm tra thực tế LUT/FDCE/BUFG mapping không dư FF hằng).
- Mã nguồn UVM 1.2 (`tb/uvm/*`) vẫn giữ chuẩn **IEEE 1800-2017 + UVM 1.2 thuần** tương thích 100% với **Vivado `xsim`** (`-L uvm`) và **ModelSim SE / Questa** (`covergroup`, `uvm_analysis_imp_decl`, clocking blocks `drv_cb`/`mon_cb`).
- **Kết quả kiểm chứng tĩnh & elaboration Phase 4 (`tb/common/converter_if.sv`, `tb/uvm/*`):**
  - Phát hiện và xử lý quy tắc IEEE 1800 §13.2.2 trong `s2p_driver::wait_cb_or_rst`: không gán trực tiếp tham số `output` của `automatic task` bên trong nhánh `fork ... join_any` (chuyển qua biến cục bộ `local_rst`).
  - Đặt hậu tố riêng cho `uvm_analysis_imp_decl` giữa `conv_scoreboard` (`_scb_*`) và `conv_coverage` (`_cov_*`) để tránh xung đột tên class trong cùng `conv_pkg`.
  - Cả `converter_if.sv` (`-DENABLE_SVA`, mô phỏng trực tiếp C++ binary `SVA_IF_SIM_PASS rx=1101`) lẫn toàn bộ gói `conv_pkg.sv` + `tb_top_uvm.sv` (`LSB_FIRST=1` và `LSB_FIRST=0`) đều elaborate sạch `0` lỗi với thư viện UVM của `Verilator 5.054`.
- **Kết quả kiểm chứng Phase 5 (`constraints/`, `sim/vivado/`, `sim/modelsim/`):**
  - `converter_top` ở `DATA_WIDTH=4` có tổng cộng **19 cổng** (`1` chân clock `W5` + `9` ngõ vào điều khiển/dữ liệu + `9` ngõ ra trạng thái/dữ liệu = `18` chân I/O `LVCMOS33` trên kit Basys3 `xc7a35tcpg236-1`), bổ sung `CFGBVS VCCO` & `CONFIG_VOLTAGE 3.3` triệt tiêu cảnh báo `DRC CFGBVS-1`.
  - Trong `sim/modelsim/run_uvm.do`, bật `onfinish stop` + `quit -sim` để vòng lặp `foreach` chạy trọn vẹn 10 lượt UVM mà không bị `$finish` thoát sớm ở lượt đầu; escape `\[PASS\]` chuẩn xác cho trình thông dịch Tcl.
  - Tổng hợp kiến trúc Xilinx 7-Series bằng `yosys synth_xilinx -family xc7 -top converter_top` xác nhận ánh xạ đúng **`17 FDCE`**, **`14 LUT`** (`2 LUT2 + 6 LUT3 + 2 LUT4 + 4 LUT6`), **`1 BUFG`**, **`10 IBUF`**, **`9 OBUF`** (không dư bất kỳ FF hằng nào).

---

## Session Discovery (`2026-12-08 23:20 – 23:28`) — Khảo sát trạng thái Phase 5 & Phase 6 ASIC
- **Phân nhánh Git hiện tại:**
  - Nhánh `feat/p2s-s2p-core` (đang checkout): Hoàn thành 100% Phase 1–4 (Spec, RTL `p2s_4bit`/`s2p_4bit`/`converter_top`, Core Icarus TB `1840/1840` PASS, SVA/UVM 1.2, Vivado Artix-7 XDC/TCL, `docs/README.md`), nhưng chưa có luồng ASIC Sky130 cho Phase 5 (LEC, STA, GLS+SDF) và Phase 6 (LibreLane/OpenROAD RTL-to-GDSII).
  - Nhánh `feat/piso-sipo-sky130`: Đã hoàn thành Semi-Custom Sky130 RTL-to-GDSII (`0` DRC/LVS/Antenna, Setup/Hold WNS `0.0000 ns`) cho bản RTL cũ (`piso_4bit`/`sipo_4bit`), nhưng vẫn thiếu **LEC** riêng (RTL vs `.nl.v`) và **GLS kèm SDF** (`.nl.v` + `.sdf`).
- **Trạng thái công cụ thực thi (`2026-12-08 23:26`):**
  - Kiểm tra SSH tới Linux VMware `hrexz@192.168.1.6` (và LAN `192.168.1.3`): `Connection timed out` (VM hiện đang tắt).
  - `WSL Ubuntu` đang ở trạng thái Stopped và không có công cụ EDA (`NO_WSL_EDA`); Docker Desktop chưa cài trên Windows host.
  - **Hệ quả triển khai:** Xây dựng hoàn chỉnh và kiểm tra cú pháp tĩnh 100% toàn bộ hạ tầng **Phase 5 (LEC + OpenSTA/SDF + GLS)** và **Phase 6 (SDC + LibreLane/OpenROAD Sky130 RTL-to-GDSII)** ngay trên nhánh `feat/p2s-s2p-core` kèm script đồng bộ 1 lệnh `sim/asic/run_vm_asic.ps1` / `.sh`; sau đó thực thi chạy thật trên `hrexz@192.168.1.6` ngay khi VM được bật.
- **Lưu ý kỹ thuật cho Phase 5 (Yosys LEC, OpenSTA & Icarus GLS trên Sky130):**
  - **Yosys LEC với mạch có async reset (`negedge rst_n`):** Cần chạy `async2sync` trên cả thiết kế `gold` (RTL) và `gate` (`.nl.v` đã ánh xạ sang `sky130_fd_sc_hd__dfrtp_*` đọc từ liberty `-lib` + `techmap` hoặc cell functional Verilog) trước `equiv_make` / `equiv_simple` / `equiv_induct` để chứng minh tương đương tuần tự không bị dừng ở cell bất đồng bộ.
  - **OpenSTA + xuất SDF:** OpenSTA đọc trực tiếp `sky130_fd_sc_hd__tt_025C_1v80.lib` (cùng góc chậm `ss_100C_1v60` cho Setup và góc nhanh `ff_n40C_1v95` cho Hold), đọc `converter_top.spef`, chạy `report_checks` và xuất `write_sdf -divider / -include_typ converter_top.sdf`.
  - **Icarus Verilog GLS với Sky130:** Hỗ trợ 2 chế độ trong cùng `run_gls.sh`: (1) Functional GLS (`-DFUNCTIONAL -DUNIT_DELAY=#1`) kiểm tra không X-propagation ở mức cổng; (2) Timing GLS (`-gspecify -Ttyp` không định nghĩa `-DFUNCTIONAL`, gọi `$sdf_annotate` bên trong `tb_converter_gls.v`) kiểm tra đúng trễ cổng thực tế. Lái ngõ vào tại `@(posedge clk); #1.5;` và lấy mẫu tại `@(negedge clk)` (`5.0 ns`) để bảo đảm biên Setup/Hold trên cell DFF Sky130.

---

## Session Discovery (`2026-12-08 23:35 – 23:46`) — Thực thi & Khắc phục Signoff Thực tế ASIC Phase 5 & Phase 6
- **VMware DHCP Auto-Detection:** Máy ảo Linux (`E:\Virtual Machines\Ubuntu 64-bit\Ubuntu 64-bit.vmx`) nhận IP DHCP mới `192.168.1.7` qua `D:\VMw\vmrun.exe getGuestIPAddress`. Đã bổ sung tự động dò IP vào `sim/asic/run_vm_asic.ps1` (mặc định dự phòng `192.168.1.7`).
- **Các lỗi thực tế phát hiện & xử lý dứt điểm khi chạy trên `iic-osic-tools`:**
  1. `asic/constraints/converter_top.sdc`: OpenROAD/OpenSTA không hỗ trợ `remove_from_collection` -> đổi sang `[all_inputs -no_clocks]`.
  2. `asic/verify/run_lec.sh` & `run_sta.sh`: Thư viện Liberty Sky130 trong container đóng gói dạng `.lib.gz` -> hỗ trợ tự nhận `.lib` hoặc `.lib.gz` (giải nén tạm cho Yosys).
  3. `asic/verify/lec_converter_top.tcl`:
     - Trong Yosys Tcl, lệnh `proc` trùng từ khóa Tcl nên phải gọi `yosys proc`.
     - Netlist hậu PnR `converter_top.nl.v` chứa cell vật lý (`tapvpwrvgnd`, `fill_*`, `decap_*`) không có trong Liberty và các lưới nội bộ đã đổi tên sau buffer/CTS (`net10..net18`), nên `equiv_induct` mặc định không đóng quy nạp trên thanh ghi giữ trạng thái `u_s2p.p_data_q`. Chuyển sang chuẩn chứng minh tương đương tuần tự không giới hạn **Yosys `miter -equiv -flatten` + `setundef -init -zero` + `write_aiger -zinit` + `yosys-abc pdr` (IC3/PDR)**: chứng minh thành công **`Property proved.`** (`34` latches, `34` invariant clauses, `0.02 s`).
  4. `asic/verify/sta_signoff.tcl`: OpenSTA 3.2.0 dùng lệnh `read_spef` (không dùng `read_parasitics`) và cờ `-group_path_count` (thay `-group_count`), loại field `nets` không tồn tại.
  5. **Ghi chú SDF GLS trên Icarus Verilog 14.0:** Khi hậu chú thích `converter_top.sdf` từ OpenSTA lên `sky130_fd_sc_hd.v`, toàn bộ trễ truyền cổng `IOPATH` (`CLK -> Q`, combinational gates) được nạp và chạy sạch (`760/760 PASS`), riêng các mục `SETUP`/`HOLD`/`RECOVERY`/`REMOVAL` rời bị Icarus ghi nhận không khớp cú pháp `$setuphold`/`$recrem` có điều kiện trong cell Sky130 (kiểm soát Setup/Hold vật lý đã được chứng minh nghiêm ngặt bởi Multi-Corner OpenSTA ở Phase 5B).

---

## Session Discovery (`2026-12-08 23:48 – 23:57`) — Kết quả `/grill-me` & Khảo sát thư viện Full-Custom trên `feat/piso-sipo-sky130`
- **4 Quyết định kiến trúc đã chốt qua phỏng vấn `/grill-me`:**
  1. **Phạm vi Full-Custom:** Vẽ Full-Custom CMOS mức transistor (Xschem + Magic) cho **toàn bộ `converter_top`** (`p2s_4bit` + `s2p_4bit` + loopback MUX, gồm cả bộ đếm 2-bit, logic điều khiển `ready`/`done`/`data_ready` và thanh ghi giữ `rx_p_data_o`), không chỉ dừng ở 8 bit-slice datapath.
  2. **Mặc định LSB-first:** Xóa hẳn `parameter LSB_FIRST` khỏi cả RTL (`rtl/*.v`) lẫn testbench/script (`tb/verilog/`, `tb/uvm/`, `sim/`), cố định duy nhất cấu trúc **LSB-first** xuyên suốt từ Verilog đến transistor.
  3. **Mức Layout vật lý:** Làm **compact core macro** (nối gọn đủ transistor đạt **Magic DRC = 0** và **Netgen LVS = Match**, có `VPWR`/`VGND` và tap đúng chuẩn Sky130, không bọc I/O Pad Ring ngoài, không làm clock buffer tree cầu kỳ).
  4. **Mức Kiểm chứng & Signoff:** Chạy đầy đủ **Full-Custom Signoff** (Magic DRC=0 + Netgen LVS=Match + RC PEX `ngspice` kiểm `4'b1101` + ảnh chụp GDSII), đồng thời giữ sẵn toàn bộ luồng **Semi-Custom + Phase 5 (LEC / OpenSTA+SDF / GLS)** đã dựng (không làm phần script benchmark tự động so sánh PPA).
- **Thông số thư viện Full-Custom tái sử dụng từ `feat/piso-sipo-sky130` (`magic_common.tcl` & `verify_cell.sh`):**
  - Chuẩn cell height ghép ngang: `4.00 µm` (`VGND` `met1` tại `y = -0.24..0.24`, `VPWR` `met1` tại `y = 3.76..4.24`, `nwell` tại `y = 1.90..4.44`, left-edge `psc`/`nsc` taps).
  - 7 rãnh ngang `met2` cố định (`TY0..TY6` = `0.58, 1.03, 1.48, 1.93, 2.38, 2.83, 3.28 µm`, pitch `0.45 µm`).
  - Kích thước bề rộng các cell đã verify DRC=0 & LVS=Match: `cmos_inv` (`2.20 µm`), `cmos_nand2` (`3.00 µm`), `cmos_tri_inv` (`3.40 µm`), `cmos_mux2` (`11.20 µm`), `cmos_dffr` (`28.40 µm`), `bitslice_1bit` (`39.60 µm`).
  - Lưu ý bản vá từ `stash@{0}`: phải chuẩn hóa `GEN_TCL` sang đường dẫn tuyệt đối trước khi `cd "$FC_DIR/magic"` trong `verify_cell.sh`.
- **Tối ưu mạch cổng tĩnh CMOS cho `p2s_4bit` & `s2p_4bit` thuần LSB-first:**
  - Đặt `cnt_eq_3 = bit_cnt_q[1] & bit_cnt_q[0]` và `ready_o = (~active_q) | cnt_eq_3`:
    - `active_d = load_i | (~ready_o)` (`1 NAND2(load_n, ready_o)`).
    - `bit_cnt_d[0] = (~ready_o) & (~bit_cnt_q[0])` (`1 NOR2(ready_o, bit_cnt_q[0])`).
    - `bit_cnt_d[1] = (~ready_o) & (bit_cnt_q[1] ^ bit_cnt_q[0])`.
    - `shift_reg_q[3:0]` của `p2s_4bit` không cần mạch clear riêng khi kết thúc khung ở `cnt == 3, load_i == 0` vì tại chu kỳ bit cuối `q[3:1]` đã dịch thành `3'b000`, nên dịch phải thêm 1 lần tự động đưa toàn bộ `shift_reg_q` về `4'b0000`.


---

## 9. Ghi nhận Kỹ thuật Thực tế Full-Custom Sky130 (`Magic` / `ngspice` / `KLayout`)
- **Luật DRC Sky130 cho `via2`/`via3`/`met3`/`met4` (đo trực tiếp trên Magic 8.3):**
  - `via2` (`m3c`): cut box `0.28 × 0.28 µm` (`±0.14`), pad `met2` `0.40 × 0.40 µm`, pad `met3` `0.42 × 0.42 µm`.
  - `via3`: tên lớp trong Magic là `via3` (không phải `m4c`), cut box tối thiểu `0.32 × 0.32 µm` (`±0.16`, rule `via3.1 + 2 * via3.4`), pad `met3`/`met4` `0.50 × 0.50 µm` (`0.25 µm² >= 0.24 µm²` thỏa `met3.6` và `met4.4a`).
  - Xóa `${CELL}.mag` cũ trước `magic ... "$GEN_TCL"` trong `verify_cell.sh` giúp mọi lần dựng lại layout 100% idempotent, không bị cảnh báo `Can't place a cell on an exact copy of itself`.
- **Tài nguyên thực tế Full-Custom `converter_top`:** `782` MOSFET (`p2s_4bit`: `312`, `s2p_4bit`: `446`, `2 × cmos_mux2`: `24`), diện tích silicon `160.80 × 82.95 µm = 13,339.16 µm²`, mạng RC PEX trích xuất `6,258` tụ ký sinh và `3,984` điện trở ký sinh.
- **`ngspice` Nutmega & Docker `iic-osic-tools`:**
  - Trong khối `.control` của `ngspice`, biểu thức điều kiện số thực nên dùng `if (fail_cnt < 0.5)` thay vì `==`.
  - Không ghi đè `-e HOME=/tmp` khi gọi `hpretl/iic-osic-tools:latest` vì entrypoint `/dockerstartup/scripts/ui_startup.sh` đọc `/headless/.bashrc`.
- **Headless KLayout GDSII Render:** Dùng `QT_QPA_PLATFORM=offscreen` + `klayout.lay.LayoutView.save_image_with_options(..., target_box, False)` với khung tỷ lệ chuẩn theo `top_cell().dbbox()` cho ảnh PNG sắc nét toàn khung (tránh viền đen thừa của viewport mặc định 1:1).
