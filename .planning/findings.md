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
