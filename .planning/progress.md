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

---

## Session Log: 2026-12-08 23:20 – 23:29 (+07:00) — Khởi động kế hoạch mở rộng ASIC Phase 5 & Phase 6
- **Actions Completed**:
  - Đối chiếu trạng thái 6 phase VLSI/ASIC trên cả 2 nhánh `feat/p2s-s2p-core` và `feat/piso-sipo-sky130`.
  - Kiểm tra kết nối tới VM Linux EDA `hrexz@192.168.1.6` và `WSL Ubuntu`.
  - Cập nhật `.planning/task_plan.md` (bổ sung Phase 7 = ASIC Phase 6 Physical Design Sky130 RTL-to-GDSII và Phase 8 = ASIC Phase 5 LEC + OpenSTA/SDF + GLS) và ghi nhận phát hiện môi trường vào `.planning/findings.md`.
- **Verification & Test Outcomes**:
  - `ssh hrexz@192.168.1.6` -> `Connection timed out` (VMware Linux VM hiện đang tắt).
  - `wsl -d Ubuntu` -> `NO_WSL_EDA`.
- **Blockers / Issues Encountered**:
  - VM Linux `hrexz@192.168.1.6` chưa bật nên chưa thể chạy trực tiếp LibreLane/OpenSTA/Yosys/Icarus ngay lúc này; sẽ hoàn thiện và kiểm tra cú pháp toàn bộ script/config/testbench Phase 5 & Phase 6 trước, sau đó chạy signoff thật ngay khi VM sẵn sàng.
- **Immediate Next Action**:
  - Triển khai **Phase 7 (Task 7.1 & 7.2)**: tạo `asic/constraints/converter_top.sdc`, `asic/semi_custom/converter_top/config.json`, `asic/semi_custom/scripts/run_librelane.sh`, và `asic/semi_custom/scripts/check_signoff.py`.

---

## Session Log: 2026-12-08 23:29 – 23:35 (+07:00) — Xây dựng hoàn chỉnh hạ tầng ASIC Phase 5 & Phase 6
- **Actions Completed**:
  - **Phase 6 (Physical Design Sky130 RTL-to-GDSII):**
    - Tạo `asic/constraints/converter_top.sdc` (100 MHz, clock uncertainty/transition, input/output delay, Sky130 HD driving cell & load, OCV derate).
    - Tạo `asic/semi_custom/converter_top/config.json`, `asic/semi_custom/scripts/run_librelane.sh` và `asic/semi_custom/scripts/check_signoff.py` (tự động xuất `.gds`/`.def`/`.nl.v`/`.pnl.v`/`.spef`, chạy Netgen LVS fail-closed và kiểm tra DRC/LVS/Antenna/WNS).
  - **Phase 5 (Post-Synthesis & Post-PnR Verification — LEC + STA + GLS/SDF):**
    - Tạo `asic/verify/lec_converter_top.tcl` và `asic/verify/run_lec.sh` (Yosys formal equivalence `async2sync` + `equiv_make` + `equiv_simple` + `equiv_induct` + `equiv_status -assert` đọc Sky130 Liberty whitebox).
    - Tạo `asic/verify/sta_signoff.tcl` và `asic/verify/run_sta.sh` (OpenSTA 3 góc `tt_025C_1v80`, `ss_100C_1v60`, `ff_n40C_1v95` kèm `.spef` và xuất `converter_top.sdf`).
    - Tạo `tb/gls/tb_converter_gls.v` (5 suite tự kiểm + khóa lỗi lệch chu kỳ ở Suite 4) và `asic/verify/run_gls.sh` (chạy cả Functional GLS `-DFUNCTIONAL` lẫn Timing SDF GLS `-gspecify -DENABLE_SDF`).
  - **Orchestration & Tài liệu:**
    - Tạo `sim/asic/run_vm_asic.ps1` và `sim/asic/run_vm_asic.sh` đồng bộ 1 lệnh sang VM Linux `hrexz@192.168.1.6` và kéo toàn bộ kết quả về Windows.
    - Cập nhật Mục 7 trong `docs/README.md` và cập nhật trạng thái trong `.planning/task_plan.md`.
- **Verification & Test Outcomes**:
  - PowerShell AST Parser (`run_vm_asic.ps1`) -> **`PS1_AST_OK`**.
  - JSON & file-path verification (`config.json`) -> **`JSON_CONFIG_OK` (3 RTL + SDC hợp lệ)**.
  - LF normalization (`10/10` Linux scripts) -> **`LF_NORMALIZATION_OK`**.
  - Python compile (`check_signoff.py`) -> **`PYTHON_SYNTAX_OK`**.
  - Bash syntax check (`bash -n` trên `5/5` `.sh`) -> **`BASH_SYNTAX_OK`**.
  - Tcl bracket/brace balance (`3/3` `.sdc`/`.tcl`) -> **`TCL_BALANCE_OK`**.
  - Verilog structure & port match (`tb_converter_gls.v` vs `rtl/converter_top.v`) -> **`GLS_BALANCE_OK`, `PORT_MATCH_OK` (`13/13` cổng)**.
  - SSH check `hrexz@192.168.1.6` -> `Connection timed out` (VM hiện đang tắt).
- **Blockers / Issues Encountered**:
  - Máy ảo Linux VMware (`hrexz@192.168.1.6`) chứa Docker `hpretl/iic-osic-tools:latest` đang tắt nên chưa chạy được Task 7.3 (sinh `.gds`, `.nl.v`, `.sdf` và chạy signoff thực tế).
- **Immediate Next Action**:
  - Người dùng bật máy ảo Linux (`192.168.1.6`), sau đó chạy `.\sim\asic\run_vm_asic.ps1 -Stage all` (hoặc báo lại để agent chạy trực tiếp và kiểm chứng signoff Task 7.3).

---

## Session Log: 2026-12-08 23:35 – 23:47 (+07:00) — Hoàn thành Thực thi & Signoff Thực tế ASIC Phase 5 & Phase 6
- **Actions Completed**:
  - Phát hiện VM Linux đang chạy tại `192.168.1.7` qua `D:\VMw\vmrun.exe getGuestIPAddress`; nâng cấp `sim/asic/run_vm_asic.ps1` tự động dò IP VMware.
  - Sửa `[all_inputs -no_clocks]` trong `asic/constraints/converter_top.sdc`, hỗ trợ `.lib.gz` trong `run_lec.sh`/`run_sta.sh`, nâng cấp Formal LEC (`lec_converter_top.tcl` + `run_lec.sh`) sang **Yosys Miter + ABC IC3/PDR**, sửa `read_spef` & `-group_path_count` trong `sta_signoff.tcl`.
  - Chạy trọn bộ thực tế Phase 6 (`run_librelane.sh`) và Phase 5 (`run_lec.sh`, `run_sta.sh`, `run_gls.sh`) trên container `hpretl/iic-osic-tools:latest` và kéo toàn bộ kết quả về Windows.
  - Cập nhật `.gitignore`, bảng kết quả thực tế Mục 7.3 trong `docs/README.md`, và đánh dấu hoàn thành 100% toàn bộ 8 Phase trong `.planning/task_plan.md`.
- **Verification & Test Outcomes**:
  - **Phase 6 (`run_vm_asic.ps1 -Stage phase6`):** `Magic DRC = 0`, `KLayout DRC = 0`, `Antenna = 0`, `Netgen LVS = Circuits match uniquely` (`110/110` devices, `114/114` nets), `Setup WNS = 0.0000 ns`, `Hold WNS = 0.0000 ns`, `164` stdcells (`17` `dfrtp_1` FFs, `1,236.19 um^2`, die `85 x 85 um^2`) -> **`SIGNOFF PASS`**.
  - **Phase 5A (`run_vm_asic.ps1 -Stage lec`):** Yosys Miter (`10` PI, `34` latches, `269` ANDs) + ABC PDR (`Invariant F[4]: 34 clauses`, `Property proved.`, `0.02 s`) -> **`LEC_PASS`**.
  - **Phase 5B (`run_vm_asic.ps1 -Stage sta`):** OpenSTA 3.2.0 + SPEF sạch 0 deprecation warning:
    - `tt_025C_1v80`: Setup `+6.2114 ns`, Hold `+0.3205 ns`, Power `251.84 uW` + xuất `converter_top.sdf` (`47.9 KB`) -> **`STA_PASS`**.
    - `ss_100C_1v60`: Setup `+4.7255 ns`, Hold `+0.7074 ns`, Power `200.00 uW` -> **`STA_PASS`**.
    - `ff_n40C_1v95`: Setup `+6.7176 ns`, Hold `+0.1247 ns`, Power `293.43 uW` -> **`STA_PASS`**.
  - **Phase 5C (`run_vm_asic.ps1 -Stage gls`):** Functional GLS (`760/760 PASS`) & Timing SDF GLS (`760/760 PASS`) -> **`GLS_RESULT: PASS`**.
- **Blockers / Issues Encountered**:
  - Đã xử lý triệt để toàn bộ 4 lỗi tương thích OpenROAD/OpenSTA/Yosys-Tcl/`.lib.gz` nêu trong `.planning/findings.md`.
- **Immediate Next Action**:
  - Toàn bộ kế hoạch trong `.planning/task_plan.md` (Phase 1 → Phase 8) đã hoàn thành 100% và sẵn sàng nghiệm thu.

---

## Session Log: 2026-12-08 23:48 – 23:59 (+07:00) — Phỏng vấn `/grill-me` & Lập kế hoạch Pure LSB-First + Full-Custom `converter_top`
- **Actions Completed**:
  - Thực hiện phỏng vấn `/grill-me` (4 câu hỏi chốt thiết kế) và kiểm tra chi tiết mã nguồn `asic/full_custom/` trên nhánh `feat/piso-sipo-sky130` (`magic_common.tcl`, `verify_cell.sh`, `cmos_mux2`, `cmos_dffr`, `bitslice_1bit`) cùng tiến độ lưu tạm trong `stash@{0}`.
  - Chốt phương trình cổng CMOS tối giản cho `p2s_4bit` (7 FF) và `s2p_4bit` (10 FF) cố định LSB-first.
  - Viết lại kế hoạch triển khai tổng thể 4 Phase (Phase A → Phase D) vào `.planning/task_plan.md` và ghi nhận toàn bộ thông số cell/layout vào `.planning/findings.md`.
- **Verification & Test Outcomes**:
  - Kiểm tra khớp chuẩn `magic_common.tcl` (pitch `4.00 µm`, 7 track `met2` `TY0..TY6`) và `verify_cell.sh` từ `feat/piso-sipo-sky130`.
- **Blockers / Issues Encountered**:
  - Máy ảo Linux VMware (`hrexz@192.168.1.6`) hiện đang tắt nên bước thực thi kiểm chứng thực tế trên Sky130 (Task D.3) sẽ chạy sau khi VM được bật.
- **Immediate Next Action**:
  - Chờ người dùng xác nhận kế hoạch mới tại `.planning/task_plan.md`, sau đó bắt đầu thực thi **Phase A**: cập nhật Spec, xóa `LSB_FIRST` khỏi `rtl/*.v` và đồng bộ testbench/scripts.

---

## Session Log: 2026-12-08 23:59 – 2026-12-09 00:02 (+07:00) — Phase A Complete
- **Actions Completed**:
  - Loại bỏ hoàn toàn `parameter LSB_FIRST` khỏi `rtl/{p2s_4bit,s2p_4bit,converter_top}.v`, `tb/verilog/tb_converter_core.v`, `sim/icarus/signals.gtkw`, `tb/uvm/*`, `sim/vivado/run_sim_uvm.tcl`, `sim/modelsim/run_uvm.do`, và cập nhật đặc tả `docs/superpowers/specs/2026-12-03-4bit-piso-sipo-design.md`.
- **Verification & Test Outcomes**:
  - `bash sim/icarus/run_icarus.sh` trên VM (`192.168.1.7`) -> `iverilog -g2001 -Wall` **0 warnings**, **`TOTAL CHECKS = 1007 | PASS = 1007 | FAIL = 0 | RESULT: PASS`**, xuất mới `sim/icarus/converter_core.vcd` khớp `14/14` tín hiệu với `signals.gtkw`.
  - `verilator --lint-only -Wall` qua `DATA_WIDTH = {2, 4, 8}` -> **0 warnings**.
  - `verilator` UVM + SVA elaboration -> **0 errors**; `tclsh` kiểm tra cú pháp `run_sim_uvm.tcl` & `run_uvm.do` -> **OK**.
- **Immediate Next Action**:
  - Triển khai **Phase B**: mang bộ cell Full-Custom đã verify từ `feat/piso-sipo-sky130`, vá `GEN_TCL` trong `verify_cell.sh`, xây dựng & verify `cmos_nor2`.

---

## Session Log: 2026-12-09 00:02 – 00:05 (+07:00) — Phase B Complete
- **Actions Completed**:
  - Chuyển toàn bộ hạ tầng Full-Custom (`verify_cell.sh` kèm vá `GEN_TCL` tuyệt đối, `magic_common.tcl`, `.spiceinit`) và 6 cell đã verify (`cmos_inv`, `cmos_nand2`, `cmos_tri_inv`, `cmos_mux2`, `cmos_dffr`, `bitslice_1bit`) từ `feat/piso-sipo-sky130`.
  - Thiết kế mới `cmos_nor2` (`xschem/cmos_nor2.{sch,sym}`, `magic/gen_cmos_nor2.tcl`, `spice/tb_cmos_nor2.spice`) với 2 PMOS nối tiếp ($W=1.50\,\mu\text{m}, L=0.15\,\mu\text{m}$) và 2 NMOS song song ($W=0.50\,\mu\text{m}, L=0.15\,\mu\text{m}$) theo pitch chuẩn `4.00 µm` (`W = 3.00 µm`).
- **Verification & Test Outcomes**:
  - Chạy thực tế trên VM (`192.168.1.7`) đủ 7 cell qua `verify_cell.sh`: toàn bộ đạt **Magic DRC = `0`** (`ABUT2_DRC=0` trên `bitslice_1bit`), **Netgen LVS = `Circuits match uniquely`**.
  - `ngspice` cho `cmos_nor2` đạt **`CMOS_NOR2_PRE: PASS`** & **`CMOS_NOR2_POST: PASS`** (`t_pHL_b = 75.3 ps`, `t_pLH_b = 109.2 ps`, `t_pHL_a = 84.3 ps`) và `bitslice_1bit` đạt **`BITSLICE_POST: PASS`**.
- **Immediate Next Action**:
  - Triển khai **Phase C**: xác minh tương đương mạch cổng (Review Focus #1) bằng Yosys trước, sau đó vẽ Xschem + Magic cho `p2s_4bit`, `s2p_4bit` và `converter_top`.


---

## Session Log: 2026-12-09 00:05 – 00:14 (+07:00) — Phase C Complete (Full-Custom `p2s_4bit`, `s2p_4bit`, `converter_top`)
- **Actions Completed**:
  - Chứng minh tương đương hình thức (Review Focus #1) giữa mạch cổng CMOS Full-Custom và `rtl/converter_top.v` bằng Yosys Miter + ABC IC3/PDR (`Property proved.`, `42` mệnh đề bất biến, `0.03 s`).
  - Mở rộng `asic/full_custom/magic/magic_common.tcl` với bộ thủ tục đi dây đa hàng sạch DRC Sky130 (`draw_via2_m3`, `draw_via3_m4` cắt `via3 = 0.32 × 0.32 µm`, `route_m1_pin_to_track`, `route_m2_pin_to_track`, `route_channel_net`) và cập nhật `verify_cell.sh` tự xóa `.mag` cũ trước khi dựng mới.
  - Thiết kế hoàn chỉnh schematic Xschem + layout Magic cho:
    - `p2s_4bit` (`312` MOSFETs: `4 × bitslice_1bit`, `3 × cmos_dffr`, `5 × cmos_nand2`, `3 × cmos_nor2`, `4 × cmos_inv`).
    - `s2p_4bit` (`446` MOSFETs: `7 × bitslice_1bit`, `3 × cmos_dffr`, `8 × cmos_nand2`, `5 × cmos_inv`).
    - `converter_top` (`782` MOSFETs: `1 × p2s_4bit` + `1 × s2p_4bit` + `2 × cmos_mux2`, kích thước `160.80 × 82.95 µm = 13,339.16 µm²`).
- **Verification & Test Outcomes**:
  - `verify_cell.sh p2s_4bit` -> `DRC_ERRORS=0`, Netgen LVS **`Circuits match uniquely`** (`19/19` devices, `28/28` nets).
  - `verify_cell.sh s2p_4bit` -> `DRC_ERRORS=0`, Netgen LVS **`Circuits match uniquely`** (`23/23` devices, `29/29` nets).
  - `verify_cell.sh converter_top` -> `DRC_ERRORS=0`, Netgen LVS **`Circuits match uniquely`** (`4/4` blocks, `23/23` nets, full-chip hierarchical match xuống mức MOSFET); trích xuất RC PEX (`converter_top.pex.spice`) gồm `782` MOSFET, `6,258` tụ ký sinh và `3,984` điện trở ký sinh.
- **Immediate Next Action**:
  - Triển khai **Phase D**: viết & chạy `tb_fc_converter_top_post.spice` (`ngspice` KLU trên RC PEX `4'b1101` + independent mode + mid-frame reset), xuất ảnh GDSII PNG bằng `klayout -b`, mở rộng `run_vm_asic.ps1/.sh -Stage full_custom`, chạy lại signoff Semi-Custom + Phase 5 cho RTL thuần LSB-first và cập nhật `docs/README.md`.


---

## Session Log: 2026-12-09 00:14 – 00:25 (+07:00) — Phase D Complete (Project 100% Verified & Signed Off)
- **Actions Completed**:
  - Tạo testbench SPICE hậu layout `asic/full_custom/spice/tb_fc_converter_top_post.spice` kiểm chứng đầy đủ reset bất đồng bộ, loopback `4'b1101` (`1 -> 0 -> 1 -> 1`), chế độ độc lập `4'b1010` và phục hồi mid-frame reset trên netlist RC PEX `converter_top.pex.spice`.
  - Tạo `asic/full_custom/scripts/render_gds.sh` (headless KLayout + `sky130A.lyp`, `save_image_with_options` toàn khung), `asic/full_custom/scripts/run_full_custom.sh`, và mở rộng `sim/asic/run_vm_asic.ps1` / `.sh` thêm `-Stage full_custom` + tích hợp vào `-Stage all`.
  - Chạy nghiệm thu trọn gói 1 lệnh `.\sim\asic\run_vm_asic.ps1 -Stage all` trên VM Linux `192.168.1.7` cho bản RTL thuần LSB-first cuối cùng và kéo toàn bộ kết quả + ảnh GDSII về Windows.
  - Cập nhật `docs/README.md` (kiến trúc thuần LSB-first, Mục 8 Full-Custom CMOS kèm ảnh GDSII) và đóng toàn bộ `.planning/{task_plan.md,findings.md,progress.md}`.
- **Verification & Test Outcomes**:
  - **Semi-Custom Phase 6 (LibreLane trên RTL thuần LSB-first):** `Magic DRC = 0`, `KLayout DRC = 0`, `Netgen LVS = 0`, `Antenna = 0`, `Setup/Hold WNS = 0.0000 ns`, `164` stdcells (`1,236.19 µm²`, Die `85 × 85 µm²`) -> **`SIGNOFF PASS`**.
  - **Phase 5A (Yosys Miter + ABC IC3/PDR LEC):** `Invariant F[4]` (34 clauses), `Property proved.` (`0.02 s`) -> **`LEC_PASS`**.
  - **Phase 5B (OpenSTA 3.2.0 + SPEF + SDF):** `tt_025C_1v80` (`+6.2114 / +0.3205 ns`, `251.84 µW`), `ss_100C_1v60` (`+4.7255 / +0.7074 ns`, `200.00 µW`), `ff_n40C_1v95` (`+6.7176 / +0.1247 ns`) -> **`STA_PASS`**.
  - **Phase 5C (Icarus GLS Functional & SDF):** **`TOTAL=760 PASS=760 FAIL=0` -> `GLS_RESULT: PASS`**.
  - **Full-Custom (`10/10` cells):** Tất cả `cmos_inv`..`converter_top` đạt **Magic DRC = `0`** & **Netgen LVS = `Circuits match uniquely`**.
  - **Post-Layout RC PEX `ngspice`:** **`CMOS_NOR2_POST: PASS`**, **`BITSLICE_POST: PASS`**, **`FC_CONVERTER_TOP_POST: PASS`** (`t_cq_tx_sv = 563.29 ps`, `t_cq_rx_rdy = 452.16 ps`, `P_avg = 295.73 µW`).
  - **KLayout GDSII PNGs:** Xuất và kiểm tra trực quan thành công `docs/report/images/{converter_top_fc.png, bitslice_1bit_fc.png, converter_top_semi.png}`.
- **Blockers / Issues Encountered**:
  - None (toàn bộ sự cố `via3` width, `ngspice` nutmega `==`, Docker `HOME` và KLayout crop đã được khắc phục triệt để và xác minh lại).
- **Immediate Next Action**:
  - Toàn bộ 4 Phase (Phase A → Phase D) trong `.planning/task_plan.md` đã hoàn thành 100%, sẵn sàng commit Phase D và bàn giao kết quả cuối cùng cho người dùng.
