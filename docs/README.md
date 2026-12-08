# Thiết kế & Kiểm chứng Bộ Chuyển Đổi Dữ Liệu 4-bit Parallel-to-Serial (P2S) và Serial-to-Parallel (S2P)

Tài liệu kỹ thuật và hướng dẫn thực thi cho đề tài **4-bit P2S & S2P Synchronous Data Converter** theo kiến trúc **2 tầng (2-Tier Core + Bonus)**:
- **Tầng 1 — Core (Chuẩn đề tài môn học VLSI-1):** Thiết kế RTL và Testbench tự kiểm tuân thủ nghiêm ngặt **IEEE 1364-2001 (Verilog-2001)**, mô phỏng trên **Icarus Verilog (`iverilog`/`vvp`) + GTKWave**, kiểm chứng từ mẫu chuẩn **`4'b1101`** cùng toàn bộ không gian trạng thái `4'h0..4'hF`, bám sát cơ sở lý thuyết vi mạch CMOS trong *Weste & Harris, CMOS VLSI Design (4th Ed., Chapters 1–4)*.
- **Tầng 2 — Bonus (Mở rộng công nghiệp):** Tái sử dụng **100% mã nguồn RTL của Tầng 1** để kiểm chứng tự động bằng **SystemVerilog Assertions (SVA, 6 nhóm luật)** + **UVM 1.2** (5 testcases đạt 100% functional coverage) và tổng hợp vật lý trên **FPGA Xilinx Artix-7 Basys3 (`xc7a35tcpg236-1` @ 100 MHz)**.

---

## 1. Kiến trúc Hệ thống & Sơ đồ Khối

```mermaid
flowchart LR
    subgraph TOP["converter_top (Shared Clock Domain: posedge clk, async active-low rst_n)"]
        direction LR
        subgraph P2S["u_p2s : p2s_4bit (7 DFFs)"]
            MUX_LOAD["2:1 MUX Array\ndo_load = load_i & ready_o"] --> SR_TX["4-bit Shift Reg\nshift_reg_q[3:0]"]
            CNT_TX["2-bit Counter\nbit_cnt_q + active_q"] --> MUX_LOAD
        end

        MUX_LB{"loopback_en_i\n2:1 MUX"}

        subgraph S2P["u_s2p : s2p_4bit (10 DFFs)"]
            SR_RX["3-bit Staging Reg\nshift_reg_q[2:0]"] --> HOLD_RX["4-bit Output Reg\np_data_q[3:0]"]
            CNT_RX["2-bit Counter\nbit_cnt_q + data_ready_q"] --> HOLD_RX
        end

        SR_TX -- "tx_serial_o\ntx_serial_valid_o" --> MUX_LB
        MUX_LB -- "s2p_serial_data\ns2p_serial_valid" --> SR_RX
    end

    TX_IN["tx_load_i\ntx_p_data_i[3:0]"] --> P2S
    P2S --> TX_STAT["tx_ready_o\ntx_done_o\ntx_serial_o\ntx_serial_valid_o"]
    RX_EXT["rx_serial_i\nrx_serial_valid_i"] -- "loopback_en_i = 0" --> MUX_LB
    S2P --> RX_OUT["rx_data_ready_o\nrx_p_data_o[3:0]"]
```

### Cấu trúc thư mục dự án

```text
vlsi-1/
├── rtl/                                # RTL Verilog-2001 dùng chung cho cả 2 tầng
│   ├── p2s_4bit.v                      # Bộ phát Parallel-to-Serial (7 DFF @ 4-bit)
│   ├── s2p_4bit.v                      # Bộ thu Serial-to-Parallel (10 DFF @ 4-bit)
│   └── converter_top.v                 # Module đỉnh tích hợp u_p2s + u_s2p
├── tb/
│   ├── verilog/
│   │   └── tb_converter_core.v         # [Tầng 1] Testbench Verilog-2001 thuần (5 Suites, 1840 checks)
│   ├── common/
│   │   └── converter_if.sv             # [Tầng 2] SV Interface + Clocking Blocks + 6 nhóm SVA
│   └── uvm/                            # [Tầng 2] Môi trường UVM 1.2 hoàn chỉnh (5 UVM Tests)
│       ├── conv_pkg.sv
│       ├── conv_env_cfg.svh
│       ├── p2s_seq_item.svh / p2s_driver.svh / p2s_monitor.svh / p2s_agent.svh
│       ├── s2p_seq_item.svh / s2p_driver.svh / s2p_monitor.svh / s2p_agent.svh
│       ├── conv_scoreboard.svh / conv_coverage.svh / conv_env.svh
│       ├── conv_sequences.svh / conv_tests.svh
│       └── tb_top_uvm.sv
├── constraints/
│   └── converter_top.xdc               # [Tầng 2] Ràng buộc 100 MHz + 19 chân kit Basys3 Artix-7
├── sim/
│   ├── icarus/                         # [Tầng 1] Script Icarus Verilog + file sóng GTKWave
│   │   ├── run_icarus.ps1
│   │   ├── run_icarus.sh
│   │   ├── signals.gtkw
│   │   └── converter_core.vcd          # File sóng thực tế đã trích xuất sẵn
│   ├── vivado/                         # [Tầng 2] Script Vivado xsim (Core + UVM) & Synth/Impl
│   │   ├── run_sim_core.tcl
│   │   ├── run_sim_uvm.tcl
│   │   └── synth_impl.tcl
│   └── modelsim/                       # [Tầng 2] Script ModelSim / Questa (Core + UVM)
│       ├── run_core.do
│       └── run_uvm.do
└── docs/
    ├── superpowers/specs/2026-12-03-4bit-piso-sipo-design.md
    └── README.md
```

---

## 2. Cơ sở Lý thuyết CMOS VLSI (*Weste & Harris, 4th Ed., Ch. 1–4*)

### 2.1. Cấu trúc Tế bào Thanh ghi Dịch MUX2 + DFF (`p2s_4bit` & `s2p_4bit`)
Theo *Weste & Harris (Chương 3 & Chương 4)*, mỗi lát cắt bit (*bit-slice*) của thanh ghi dịch nạp song song được tạo thành từ một bộ chọn kênh tĩnh **2:1 Static CMOS Multiplexer** ghép trước một **Positive-Edge-Triggered Master-Slave D Flip-Flop**:

$$D_k = \text{do\_load} \;?\; \text{p\_data\_i}[k] \;:\; Q_{\text{neighbor}}, \qquad \text{do\_load} = \text{load\_i} \land \text{ready\_o}$$

- **Bảo vệ chống ghi đè giữa khung:** Nhờ cổng hóa `do_load = load_i && ready_o`, khi `p2s_4bit` đang dịch dở các bit `0..2` (`ready_o = 0`), việc bên phát giữ `load_i = 1` không làm ghi đè thanh ghi dịch. Tại chu kỳ xuất bit thứ 4 (`bit_cnt_q == 3`), `ready_o` bật sớm lên `1` để cho phép chốt ngay từ kế tiếp tại cạnh lên kế cận (**0-bubble back-to-back**, đạt thông lượng tối đa 1 bit/clock hay 4 chu kỳ/từ).
- **Thiết kế tối giản Flip-Flop (0 Constant FF):**
  - `p2s_4bit` (`DATA_WIDTH = 4`): dùng đúng **7 DFF** (`shift_reg_q[3:0]`, `bit_cnt_q[1:0]`, `active_q`), xuất trực tiếp `serial_o` từ đầu thanh ghi dịch mà không tốn thêm FF đệm dư thừa.
  - `s2p_4bit` (`DATA_WIDTH = 4`): chỉ cần **3 DFF dịch tạm** (`shift_reg_q[2:0]`) ghép tổ hợp với bit thứ 4 vừa tới (`next_word = LSB_FIRST ? {serial_i, shift_reg_q} : {shift_reg_q, serial_i}`) để chốt thẳng vào **4 DFF giữ ngõ ra** (`p_data_q[3:0]`) cùng `bit_cnt_q[1:0]` và `data_ready_q` (**10 DFF** tổng cộng). Nhờ đó `rx_p_data_o` luôn giữ ổn định từ vừa khôi phục trong suốt quá trình dịch khung kế tiếp và hoàn toàn sạch cảnh báo `Synth 8-3332` trên Vivado.
  - Kết quả tổng hợp thực tế kiến trúc Xilinx Artix-7 (`xc7`): **17 `FDCE`**, **14 `LUT`** (`2 LUT2 + 6 LUT3 + 2 LUT4 + 4 LUT6`), **1 `BUFG`**, **10 `IBUF`**, **9 `OBUF`**.

### 2.2. Điều kiện Đồng bộ Xung nhịp (*Clock Synchronization & Sequencing Constraints*)
Do `u_p2s` và `u_s2p` hoạt động trên cùng miền xung nhịp cạnh lên `clk` ($T_c = 10\text{ ns}$ tại $100\text{ MHz}$), đường truyền nối tiếp `tx_serial_o -> rx_serial_i` qua MUX `loopback_en_i` tuân theo hai bất đẳng thức định thời cơ bản (*Weste & Harris, Mục 3.5*):

1. **Ràng buộc Cực đại (Setup / Max-Delay Constraint):**
   $$t_{pcq,\text{P2S}} + t_{pd,\text{mux}} + t_{\text{setup,S2P}} \le T_c - t_{\text{skew}}$$
   Đảm bảo bit nối tiếp mới do `u_p2s` phát ra sau cạnh lên thứ $k$ kịp ổn định trước cạnh lên thứ $k+1$ để `u_s2p` lấy mẫu chính xác.

2. **Ràng buộc Cực tiểu (Hold / Min-Delay Constraint — Chống Race-Through):**
   $$t_{ccq,\text{P2S}} + t_{cd,\text{mux+wire}} \ge t_{\text{hold,S2P}} + t_{\text{skew}}$$
   Nhờ độ trễ nhiễm bẩn $t_{ccq}$ của DFF bên phát lớn hơn thời gian giữ $t_{\text{hold}}$ của DFF bên thu trên mạng cây xung nhịp đồng bộ (`BUFG`), tại đúng cạnh lên `clk` thứ $k$, `u_s2p` chốt an toàn giá trị bit của chu kỳ trước đó trước khi ngõ ra `tx_serial_o` kịp chuyển sang bit tiếp theo — **loại bỏ hoàn toàn hiện tượng trượt bit (*bit slip*)**.

---

## 3. Phân tích Căn chỉnh Bit (*Bit Alignment*) trên GTKWave với mẫu `4'b1101`

Xét chế độ nối vòng mặc định (`loopback_en_i = 1`) khi nạp từ mẫu bất đối xứng **`4'b1101`** (`0xD`: $b_3=1, b_2=1, b_1=0, b_0=1$):

```text
Cycle            : |  1  |  2  |  3  |  4  |  5  |  6  |  7  |
Posedge #        : 0     1     2     3     4     5     6     7
clk              : /‾‾\__/‾‾\__/‾‾\__/‾‾\__/‾‾\__/‾‾\__/‾‾\__/
tx_load_i        : __/‾‾‾\____________________________________  (Chốt 4'b1101 tại Posedge 1)
tx_ready_o       : ‾‾‾‾‾‾\_________________/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾  (Bận ở Cycle 2..4; lên 1 ở Cycle 5)
tx_serial_valid_o: ______/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\____________  (Khung 4 bit hợp lệ suốt Cycle 2..5)
lsb_tx_serial_o  : ______< b0=1| b1=0| b2=1| b3=1>____________  (LSB_FIRST=1: truyền 1 -> 0 -> 1 -> 1)
msb_tx_serial_o  : ______< b3=1| b2=1| b1=0| b0=1>____________  (LSB_FIRST=0: truyền 1 -> 1 -> 0 -> 1)
tx_done_o        : ________________________/‾‾‾‾‾\____________  (Báo bit cuối khung ở Cycle 5)
u_s2p.bit_cnt_q  : <  0  |  0  |  1  |  2  |  3  |  0  |  0  >  (Đếm số bit S2P đã thu trong khung)
rx_data_ready_o  : ______________________________/‾‾‾‾‾\______  (Xung Data Ready đúng 1 chu kỳ ở Cycle 6)
rx_p_data_o[3:0] : <            0000             ><   1101   =  (Khôi phục chuẩn 4'b1101 và giữ ổn định)
```

### Cách đọc 4 nhóm tín hiệu trong `sim/icarus/signals.gtkw`
Khi mở file sóng `sim/icarus/converter_core.vcd` kèm cấu hình `sim/icarus/signals.gtkw` (đã phóng sẵn vào cửa sổ `0 ns .. 110 ns` của Suite 1):
1. **`1_Clock_Reset` (`clk`, `rst_n`, `loopback_en_i`):** Kiểm tra `rst_n` giải phóng đồng bộ lên `1` sau cạnh lên `clk` và `loopback_en_i = 1`.
2. **`2_P2S_Parallel_Load` (`tx_load_i`, `tx_p_data_i`, `lsb_tx_ready_o`, `do_load`, `shift_reg_q`):** Tại `Posedge 1` (`t = 35 ns`), `do_load = 1` nạp `4'b1101` (`0xD`) vào `shift_reg_q[3:0]`; ngay lập tức `lsb_tx_ready_o` hạ xuống `0`.
3. **`3_Serial_Link_Alignment` (`tx_serial_valid_o`, `tx_serial_o`, `tx_done_o`, `u_s2p.bit_cnt_q` của cả LSB & MSB):**
   - Trong `Cycle 2..5` (`35 ns .. 75 ns`), `u_dut_lsb` dịch ra `1, 0, 1, 1` trong khi `u_dut_msb` dịch ra `1, 1, 0, 1` — chứng minh hai chuẩn thứ tự bit hoạt động độc lập và rõ ràng.
   - `u_s2p` lấy mẫu từng bit tại các cạnh lên `Posedge 2, 3, 4, 5` (`45, 55, 65, 75 ns`), làm `bit_cnt_q` tăng tuần tự `0 -> 1 -> 2 -> 3`.
   - Ở `Cycle 5` (`65 ns .. 75 ns`), `tx_done_o` và `tx_ready_o` cùng bật lên `1` báo hiệu đang phát bit thứ 4 cuối khung.
4. **`4_S2P_Data_Ready_Output` (`rx_data_ready_o`, `rx_p_data_o[3:0]`):** Ngay sau `Posedge 5` (`t = 75 ns` — tròn **5 chu kỳ clock** kể từ cạnh nạp `Posedge 1`), cả `lsb_rx_p_data_o` lẫn `msb_rx_p_data_o` đều cập nhật sang `4'b1101` (`0xD`) đồng thời `rx_data_ready_o` bật lên `1` trong đúng **1 chu kỳ** (`75 ns .. 85 ns`) rồi tự hạ về `0`, giữ nguyên dữ liệu `4'b1101` ổn định ở các chu kỳ sau.

---

## 4. Hướng dẫn Cài đặt Nhanh Icarus Verilog & GTKWave trên Windows

Nếu máy Windows chưa có sẵn `iverilog`, `vvp` và `gtkwave` trên biến môi trường `PATH`, có thể cài nhanh trong 1 phút bằng một trong ba cách sau:

### Cách 1: Dùng Scoop (Khuyến nghị — gọn nhẹ, tự thêm vào `PATH`)
```powershell
scoop install iverilog gtkwave
```

### Cách 2: Dùng MSYS2 / Winget
```powershell
winget install -e --id MSYS2.MSYS2
# Mở cửa sổ MSYS2 UCRT64 và chạy:
pacman -S mingw-w64-ucrt-x86_64-iverilog mingw-w64-ucrt-x86_64-gtkwave
# Thêm C:\msys64\ucrt64\bin vào biến môi trường PATH của Windows
```

### Cách 3: Bộ cài đồ họa `.exe` chính thức cho Windows
- Tải gói cài đặt tích hợp sẵn cả **Icarus Verilog + GTKWave** tại: https://bleyer.org/icarus/
- Trong quá trình cài đặt, tích chọn ô **"Add executable folder(s) to the user PATH"** và **"Install GTKWave"**.

> **Mẹo:** File sóng thực tế `sim/icarus/converter_core.vcd` đã được chạy kiểm chứng (`1840/1840 PASS`) và lưu sẵn trong kho mã nguồn, nên bạn có thể mở xem ngay bằng `gtkwave sim/icarus/converter_core.vcd sim/icarus/signals.gtkw` ngay cả trước khi biên dịch lại.

---

## 5. Bảng Lệnh Thực Thi Toàn Dự Án (Tầng 1 & Tầng 2)

Tất cả các lệnh dưới đây được chạy từ thư mục gốc của dự án (`e:\Project\vlsi-1`):

| Tầng | Mục đích | Môi trường | Lệnh thực thi |
| :--- | :--- | :--- | :--- |
| **Tầng 1 (Core)** | Biên dịch `iverilog -g2001 -Wall` & chạy 5 Test Suites | Windows PowerShell | `.\sim\icarus\run_icarus.ps1` |
| **Tầng 1 (Core)** | Biên dịch, mô phỏng & mở trực tiếp sóng GTKWave | Windows PowerShell | `.\sim\icarus\run_icarus.ps1 -Wave` |
| **Tầng 1 (Core)** | Biên dịch, mô phỏng & mở sóng trên Linux / Git Bash | Bash | `bash sim/icarus/run_icarus.sh --wave` |
| **Tầng 1 (Core)** | Mở trực tiếp file sóng `4'b1101` đã trích xuất sẵn | GTKWave | `gtkwave sim/icarus/converter_core.vcd sim/icarus/signals.gtkw` |
| **Tầng 2 (Bonus)** | Chạy lại Core Testbench trên Vivado `xsim` | Vivado CLI | `vivado -mode batch -source sim/vivado/run_sim_core.tcl` |
| **Tầng 2 (Bonus)** | Chạy lại Core Testbench trên ModelSim / Questa | ModelSim / Questa | `vsim -c -do sim/modelsim/run_core.do` |
| **Tầng 2 (Bonus)** | Chạy đủ 10 lượt UVM 1.2 + SVA (`5 tests x LSB_FIRST=1/0`) | Vivado `xsim` | `vivado -mode batch -source sim/vivado/run_sim_uvm.tcl` |
| **Tầng 2 (Bonus)** | Chạy đủ 10 lượt UVM 1.2 + SVA + xuất báo cáo Coverage | Questa / ModelSim SE | `vsim -c -do sim/modelsim/run_uvm.do` |
| **Tầng 2 (Bonus)** | Tổng hợp & đặt dây FPGA Basys3 Artix-7 (`100 MHz`) | Vivado CLI | `vivado -mode batch -source sim/vivado/synth_impl.tcl` |

---

## 6. Bảng Ánh Xạ Chân FPGA Digilent Basys3 (`xc7a35tcpg236-1`)

File ràng buộc `constraints/converter_top.xdc` ánh xạ đầy đủ 19 cổng của `converter_top` sang chuẩn `LVCMOS33` (`3.3 V`):

| Cổng `converter_top` | Hướng | Phần tử trên kit Basys3 | Chân FPGA (`CPG236`) | Chức năng thực nghiệm |
| :--- | :--- | :--- | :--- | :--- |
| `clk` | Input | On-board 100 MHz Osc | `W5` | Xung nhịp hệ thống $100\text{ MHz}$ ($T_c = 10\text{ ns}$) |
| `rst_n` | Input | Slide Switch `SW15` | `R2` | Gạt lên = hoạt động (`1`), gạt xuống = reset (`0`) |
| `loopback_en_i` | Input | Slide Switch `SW6` | `W14` | `1`: nối vòng P2S -> S2P; `0`: kênh độc lập |
| `tx_load_i` | Input | Pushbutton `BTNC` | `U18` | Nút nhấn nạp từ song song |
| `tx_p_data_i[3:0]` | Input | Slide Switches `SW3..SW0` | `W17, W16, V16, V17` | Đặt từ dữ liệu 4-bit (ví dụ `1101`) |
| `rx_serial_valid_i` | Input | Slide Switch `SW5` | `V15` | Cờ bit hợp lệ ngoài khi `loopback_en_i = 0` |
| `rx_serial_i` | Input | Slide Switch `SW4` | `W15` | Dữ liệu nối tiếp ngoài khi `loopback_en_i = 0` |
| `rx_p_data_o[3:0]` | Output | LEDs `LED3..LED0` | `V19, U19, E19, U16` | Hiển thị từ song song 4-bit đã thu tại S2P |
| `rx_data_ready_o` | Output | LED `LED4` | `W18` | Xung cờ **Data Ready** |
| `tx_serial_o` | Output | LED `LED5` | `U15` | Ngõ ra nối tiếp của P2S |
| `tx_serial_valid_o` | Output | LED `LED6` | `U14` | Khung hiệu lực bit nối tiếp của P2S |
| `tx_done_o` | Output | LED `LED7` | `V14` | Xung báo bit thứ 4 cuối khung của P2S |
| `tx_ready_o` | Output | LED `LED8` | `V13` | Cờ báo P2S sẵn sàng nhận lệnh nạp |


---

## 7. Luồng ASIC SkyWater 130nm — Phase 5 (LEC / STA / GLS) & Phase 6 (RTL-to-GDSII)

Dùng lại 100% mã nguồn RTL `rtl/{p2s_4bit.v, s2p_4bit.v, converter_top.v}` trên PDK **SkyWater 130nm (`sky130A`, `sky130_fd_sc_hd`)** trong container `hpretl/iic-osic-tools:latest` (VMware Linux VM, tự động nhận diện IP qua `vmrun` trong `run_vm_asic.ps1`):

### 7.1. Thành phần chính
* **Ràng buộc SDC (`asic/constraints/converter_top.sdc`):** Clock `100 MHz` (`10.0 ns`), clock uncertainty `0.25 ns`, input/output delay (`max 2.0 ns`, `min 0.5 ns`), `sky130_fd_sc_hd__inv_2` driving cell, tải `0.03344 pF`, OCV derate `0.95 / 1.05`.
* **Phase 6 — Physical Design (`asic/semi_custom/`):**
  * `converter_top/config.json`: Floorplan `85 x 85 µm²`, PDN ring/grid, Placement, CTS, Routing, SPEF extraction.
  * `scripts/run_librelane.sh` & `scripts/check_signoff.py`: Xuất `.gds`, `.def`, `.nl.v`, `.pnl.v`, `.spef`, `.lvs.spice`, chạy **Netgen LVS** độc lập (`Circuits match uniquely`) và kiểm tra tự động `Magic DRC = 0`, `KLayout DRC = 0`, `LVS = 0`, `Antenna = 0`, `Setup/Hold WNS >= 0`.
* **Phase 5 — Post-Synthesis & Post-PnR Verification (`asic/verify/`, `tb/gls/`):**
  * **5A. LEC (`lec_converter_top.tcl`, `run_lec.sh`):** Yosys xây dựng miter chuẩn hóa tên cổng (`async2sync`, `dfflegalize`, `miter -equiv`) + ABC **IC3/PDR** chứng minh tương đương tuần tự không giới hạn chu kỳ (*unbounded*) giữa RTL gốc và netlist hậu PnR `converter_top.nl.v`.
  * **5B. OpenSTA đa góc PVT + xuất SDF (`sta_signoff.tcl`, `run_sta.sh`):** Phân tích Setup (`ss_100C_1v60`), Hold (`ff_n40C_1v95`), Typical (`tt_025C_1v80`) kèm parasitic `.spef` và xuất file trễ **`asic/verify/results/converter_top.sdf`**.
  * **5C. Gate-Level Simulation (`tb/gls/tb_converter_gls.v`, `run_gls.sh`):** Chạy đủ 5 suite kiểm thử (`4'b1101`, `4'h0..4'hF`, 0-bubble back-to-back, full-duplex + bit-gap, mid-frame async reset) ở cả 2 chế độ: **Functional GLS** (`-DFUNCTIONAL`) và **Timing SDF GLS** (`-gspecify -DENABLE_SDF`).

### 7.2. Lệnh thực thi trọn bộ trên máy ảo Linux EDA
Khi máy ảo Linux VMware đang chạy, thực thi từ Windows PowerShell hoặc Git Bash (`run_vm_asic.ps1` tự động dò IP của VM qua `vmrun`, có thể ghi đè bằng `-VmHost hrexz@<IP>`):

| Mục tiêu | Windows PowerShell | Linux / Git Bash |
| :--- | :--- | :--- |
| Chạy trọn bộ Phase 6 (GDSII) → Phase 5 (LEC + STA/SDF + GLS) | `.\sim\asic\run_vm_asic.ps1 -Stage all` | `bash sim/asic/run_vm_asic.sh all` |
| Chỉ chạy Phase 6 (LibreLane Floorplan → Routing → GDSII + LVS) | `.\sim\asic\run_vm_asic.ps1 -Stage phase6` | `bash sim/asic/run_vm_asic.sh phase6` |
| Chỉ chạy Phase 5A (Yosys Miter + ABC IC3/PDR Formal LEC) | `.\sim\asic\run_vm_asic.ps1 -Stage lec` | `bash sim/asic/run_vm_asic.sh lec` |
| Chỉ chạy Phase 5B (Multi-Corner OpenSTA + xuất SDF) | `.\sim\asic\run_vm_asic.ps1 -Stage sta` | `bash sim/asic/run_vm_asic.sh sta` |
| Chỉ chạy Phase 5C (Functional + SDF Gate-Level Simulation) | `.\sim\asic\run_vm_asic.ps1 -Stage gls` | `bash sim/asic/run_vm_asic.sh gls` |

### 7.3. Kết quả Nghiệm thu Thực tế trên SkyWater 130nm (`converter_top`, 100 MHz)

| Hạng mục Signoff / Verification | Công cụ & Đầu vào | Kết quả đo thực tế | Trạng thái |
| :--- | :--- | :--- | :--- |
| **Physical Layout & Area** | LibreLane / OpenROAD (`sky130_fd_sc_hd`) | `164` stdcells (`17` `dfrtp_1` FFs), StdCell `1,236.19 um^2`, Core `4,604.42 um^2`, Die `85 x 85 um^2` (`7,225.00 um^2`) | **PASS** |
| **Physical Signoff (DRC / LVS / Antenna)** | Magic + KLayout + Netgen (`converter_top.lvs.spice` vs `.pnl.v`) | Magic DRC = `0`, KLayout DRC = `0`, Antenna = `0`, Netgen LVS = **`Circuits match uniquely`** (`110/110` devices, `114/114` nets) | **SIGNOFF PASS** |
| **Phase 5A — Formal LEC** | Yosys 0.71 Miter + ABC IC3/PDR (`rtl/*.v` vs `converter_top.nl.v`) | `10` PI / `34` latches / `269` ANDs; `Invariant F[4]` (34 clauses), **`Property proved.`** (`0.02 s`) | **LEC_PASS** |
| **Phase 5B — OpenSTA (`tt_025C_1v80`)** | OpenSTA 3.2.0 + `converter_top.spef` + `converter_top.sdc` | Setup Slack = **`+6.2114 ns`**, Hold Slack = **`+0.3205 ns`**, Power = `251.84 uW`, xuất `converter_top.sdf` (`47.9 KB`) | **STA_PASS** |
| **Phase 5B — OpenSTA (`ss_100C_1v60`)** | OpenSTA 3.2.0 (worst-case Setup corner) | Setup Slack = **`+4.7255 ns`** ($f_{\max} \approx 189\text{ MHz}$), Hold Slack = **`+0.7074 ns`**, Power = `200.00 uW` | **STA_PASS** |
| **Phase 5B — OpenSTA (`ff_n40C_1v95`)** | OpenSTA 3.2.0 (worst-case Hold corner) | Setup Slack = **`+6.7176 ns`**, Hold Slack = **`+0.1247 ns`**, Power = `293.43 uW` | **STA_PASS** |
| **Phase 5C — Functional GLS** | Icarus Verilog 14.0 (`-DFUNCTIONAL -DUNIT_DELAY=#1`) | 5 Suites: **`TOTAL=760 PASS=760 FAIL=0`** (`converter_gls_func.vcd`) | **GLS_RESULT: PASS** |
| **Phase 5C — Timing SDF GLS** | Icarus Verilog 14.0 (`-gspecify -Ttyp -DENABLE_SDF` + `.sdf`) | 5 Suites: **`TOTAL=760 PASS=760 FAIL=0`** (`converter_gls_sdf.vcd`) | **GLS_RESULT: PASS** |
