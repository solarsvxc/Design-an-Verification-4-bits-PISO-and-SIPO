# Design Specification: 4-bit Parallel-to-Serial (P2S) and Serial-to-Parallel (S2P) Converter

**Ngày tạo / Cập nhật:** 2026-12-08  
**Dự án:** `vlsi-1` — Thiết kế và kiểm chứng bộ chuyển đổi dữ liệu 4-bit song song ↔ nối tiếp **cố định LSB-first (UART-style)** xuyên suốt:
* **Tầng 1 — Core (Bắt buộc theo đề tài môn học):** RTL & Testbench **Verilog-2001 thuần** chạy trực tiếp trên **Icarus Verilog (`iverilog`/`vvp`) + GTKWave**, bám sát lý thuyết thanh ghi dịch CMOS trong *Weste & Harris (4th Ed., Ch. 1–4)*.  
* **Tầng 2 — Bonus (Mở rộng nâng cao):** Kiểm chứng **SVA + UVM 1.2**, luồng **Semi-Custom ASIC SkyWater 130nm** (`LibreLane` + `LEC` + `OpenSTA/SDF` + `GLS`) và **Full-Custom CMOS Layout** mức transistor (`Xschem` + `Magic` + `Netgen LVS` + `ngspice` RC PEX + ảnh chụp GDSII) cho toàn bộ `converter_top`.  

**Trạng thái:** Đã chuẩn hóa (Fixed LSB-first + Full-Custom Sky130 Compact Core).

---

## 1. Mục tiêu, Cơ sở lý thuyết VLSI & Quy ước thiết kế

### 1.1. Bám sát yêu cầu đề tài
1. **Khối phát P2S (`p2s_4bit`):** Thanh ghi dịch 4-bit có ngõ điều khiển nạp song song (`load_i` — *parallel load control*) và ngõ ra dữ liệu nối tiếp (`serial_o`), kèm cờ sẵn sàng (`ready_o`) và tín hiệu định khung bit hợp lệ (`serial_valid_o`).
2. **Khối thu S2P (`s2p_4bit`):** Thanh ghi dịch nối tiếp 4-bit thu `serial_i` và bật cờ **`data_ready_o`** (*'Data Ready' flag*) ngay khi gom đủ 4 bit hợp lệ.
3. **Kết nối đồng bộ xung nhịp chung (`converter_top`):** Cho phép nối trực tiếp ngõ ra nối tiếp của P2S vào ngõ vào nối tiếp của S2P trên cùng miền xung nhịp `clk` (mặc định nối vòng `loopback_en_i = 1` theo đúng yêu cầu đề bài, đồng thời hỗ trợ `loopback_en_i = 0` để P2S và S2P hoạt động song công độc lập).
4. **Kiểm chứng & Phân tích sóng GTKWave:** Nạp từ mẫu **`4'b1101`** (và quét vét cạn `4'h0..4'hF`), dịch nối tiếp qua đường dây chung, xác nhận S2P khôi phục chính xác **`4'b1101`**, xuất tệp `.vcd` + cấu hình `.gtkw` để phân tích **căn chỉnh bit (*bit alignment*)** và **đồng bộ xung nhịp (*clock synchronization*)**.

### 1.2. Liên hệ lý thuyết CMOS VLSI (*Weste & Harris, 4th Ed., Ch. 1–4*)
* **Cấu trúc tế bào thanh ghi dịch P2S (Ch. 3 & Ch. 4):** Mỗi bit của thanh ghi dịch 4-bit tương đương một **Positive-Edge-Triggered D Flip-Flop** ghép sau bộ chọn **2:1 Static CMOS MUX** điều khiển bởi `do_load = load_i & ready_o`:
  $$D_k = \text{do\_load} \;?\; \text{p\_data\_i}[k] \;:\; Q_{\text{neighbor}}$$
  Việc cổng hóa `load_i` với `ready_o` giúp mạch hoạt động đúng như thanh ghi nạp song song cổ điển khi P2S đang rảnh (`ready_o == 1`), đồng thời bảo vệ dữ liệu đang dịch không bị ghi đè nếu bên phát giữ `load_i` lâu hơn 1 chu kỳ (tương thích hoàn toàn với bắt tay `valid`/`ready` ở Tầng 2).
* **Cấu trúc S2P & cờ `data_ready_o`:** Gồm chuỗi DFF dịch nối tiếp có cổng cho phép (`serial_valid_i`), bộ đếm modulo-4 (`bit_cnt_q` 2-bit) và thanh ghi chốt từ song song `p_data_o[3:0]` để ngõ ra không bị nhấp nháy trong lúc đang dịch khung tiếp theo.
* **Điều kiện đồng bộ xung nhịp (Sequencing Constraints — Weste & Harris Ch. 3):** Vì P2S và S2P dùng chung `clk` cạnh lên, đường truyền trực tiếp `tx_serial_o` → `rx_serial_i` thỏa mãn:
  * **Max-delay (Setup):** $t_{pcq,\text{P2S}} + t_{pd,\text{mux}} + t_{setup,\text{S2P}} \le T_c$ (dễ dàng đạt tại 100 MHz, $T_c = 10\text{ ns}$).
  * **Min-delay (Hold / chống race-through):** $t_{ccq,\text{P2S}} + t_{cd,\text{wire}} \ge t_{hold,\text{S2P}}$. Nhờ độ trễ truyền qua DFF ($t_{ccq}$), tại cạnh lên `clk` thứ $k$, S2P lấy mẫu an toàn giá trị bit cũ trước khi P2S kịp đổi sang bit $k+1$ — không xảy ra trượt bit (*bit slip*).

### 1.3. Quy ước chung
* **Ngôn ngữ RTL & Core Testbench (Tầng 1):** Chuẩn **IEEE 1364-2001 (Verilog-2001)** nghiêm ngặt (`.v`), dùng `function integer clog2` nội bộ thay cho `$clog2`, biên dịch sạch với `iverilog -g2001 -Wall`.
* **Reset:** Tích cực mức thấp, bất đồng bộ (`rst_n == 0`), giải phóng đồng bộ với cạnh lên `clk`.
* **Thứ tự bit (`LSB_FIRST`):** Tham số hóa compile-time (`1`: truyền `data[0]` trước kiểu UART — mặc định; `0`: truyền `data[3]` trước kiểu SPI). Từ kiểm thử **`4'b1101`** bất đối xứng (`1101 != 1011`) giúp phát hiện ngay lỗi đảo thứ tự bit hoặc lệch khung 1 chu kỳ.
* **Thông lượng:** Hỗ trợ truyền đơn lẻ và truyền liên tiếp không chu kỳ nghỉ (*0-bubble back-to-back*, 4 chu kỳ/từ 4-bit).

---

## 2. Đặc tả chi tiết RTL dùng chung cho cả 2 tầng (`rtl/`)

### 2.1. Khối 1: `p2s_4bit` (`rtl/p2s_4bit.v`)

Bộ phát chuyển đổi dữ liệu song song 4-bit sang chuỗi nối tiếp 1-bit.

#### Tham số (Parameters)
| Tham số | Mặc định | Mô tả |
| :--- | :--- | :--- |
| `DATA_WIDTH` | `4` | Độ rộng từ dữ liệu song song (hỗ trợ ≥ 2, mặc định 4-bit). |
| `LSB_FIRST` | `1` | `1`: dịch LSB `p_data_i[0]` trước; `0`: dịch MSB `p_data_i[DATA_WIDTH-1]` trước. |

#### Giao diện cổng (`p2s_4bit`)
| Tên tín hiệu | Độ rộng | Hướng | Kiểu mạch | Sau Reset | Mô tả chức năng & Timing |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `clk` | 1 bit | Input | — | — | Xung nhịp hệ thống (`posedge clk`). |
| `rst_n` | 1 bit | Input | — | — | Reset tích cực mức thấp bất đồng bộ (`0`: xóa bộ đếm, thanh ghi dịch và ngõ ra về `0`). |
| `load_i` | 1 bit | Input | — | — | Điều khiển nạp song song (*Parallel Load* / `valid`). Chốt `p_data_i` tại `posedge clk` khi `load_i && ready_o`. |
| `p_data_i` | `[DATA_WIDTH-1:0]` | Input | — | — | Từ dữ liệu song song cần phát (ví dụ `4'b1101`). |
| `ready_o` | 1 bit | Output | Tổ hợp từ FF (`~active_q \|\| (bit_cnt_q == LAST_BIT)`) | `1'b1` | Báo P2S sẵn sàng nhận lệnh `load_i` mới (khi đang rảnh hoặc đang xuất bit cuối cùng). Không phụ thuộc tổ hợp vào `load_i`. |
| `serial_valid_o` | 1 bit | Output | Thanh ghi (`serial_valid_q`) | `1'b0` | Mức `1` trong suốt 4 chu kỳ xuất 4 bit hợp lệ của mỗi từ (giữ `1` liên tục `4*N` chu kỳ nếu nạp `N` từ back-to-back). |
| `serial_o` | 1 bit | Output | Thanh ghi (từ `shift_reg_q`) | `1'b0` | Ngõ ra dữ liệu nối tiếp (`shift_reg_q[0]` nếu `LSB_FIRST=1`; `shift_reg_q[DATA_WIDTH-1]` nếu `LSB_FIRST=0`). Về `0` khi rảnh. |
| `done_o` | 1 bit | Output | Tổ hợp từ FF (`active_q && (bit_cnt_q == LAST_BIT)`) | `1'b0` | Xung `1` đúng 1 chu kỳ tại bit thứ 4 của khung, trùng lúc `ready_o` bật lại lên `1`. |

#### Nguyên lý hoạt động nội bộ (`p2s_4bit`)
* Sử dụng duy nhất thanh ghi dịch `shift_reg_q[DATA_WIDTH-1:0]` (4 DFF, không dư FF hằng `0`), xuất trực tiếp bit đầu ra `serial_o`.
* Đặt `do_load = load_i && ready_o` và `LAST_BIT = DATA_WIDTH - 1`:
  * Khi `do_load == 1` tại `posedge clk`: nạp `shift_reg_q <= p_data_i`, `active_q <= 1'b1`, `serial_valid_q <= 1'b1`, `bit_cnt_q <= 0`.
  * Ở 3 cạnh lên kế tiếp (`active_q && bit_cnt_q < LAST_BIT`): dịch `shift_reg_q` (`{1'b0, shift_reg_q[DATA_WIDTH-1:1]}` nếu `LSB_FIRST=1`; `{shift_reg_q[DATA_WIDTH-2:0], 1'b0}` nếu `LSB_FIRST=0`) và tăng `bit_cnt_q <= bit_cnt_q + 1'b1`.
  * Tại cạnh lên thứ 4 (`active_q && bit_cnt_q == LAST_BIT`) nếu `load_i == 0`: trở về rảnh (`active_q <= 1'b0`, `serial_valid_q <= 1'b0`, `bit_cnt_q <= 0`, `shift_reg_q <= {DATA_WIDTH{1'b0}}`).

---

### 2.2. Khối 2: `s2p_4bit` (`rtl/s2p_4bit.v`)

Bộ thu chuỗi nối tiếp 1-bit thành từ dữ liệu song song 4-bit kèm cờ `data_ready_o`.

#### Tham số (Parameters)
| Tham số | Mặc định | Mô tả |
| :--- | :--- | :--- |
| `DATA_WIDTH` | `4` | Độ rộng từ song song đầu ra (hỗ trợ ≥ 2, mặc định 4-bit). |
| `LSB_FIRST` | `1` | `1`: bit đến đầu tiên đặt vào LSB `[0]`; `0`: bit đến đầu tiên đặt vào MSB `[DATA_WIDTH-1]`. |

#### Giao diện cổng (`s2p_4bit`)
| Tên tín hiệu | Độ rộng | Hướng | Kiểu mạch | Sau Reset | Mô tả chức năng & Timing |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `clk` | 1 bit | Input | — | — | Xung nhịp hệ thống (`posedge clk`). |
| `rst_n` | 1 bit | Input | — | — | Reset tích cực mức thấp bất đồng bộ. |
| `serial_valid_i` | 1 bit | Input | — | — | Cho phép dịch bit trên `serial_i`. Khi `serial_valid_i == 0`, S2P giữ nguyên bộ đếm và các bit đã thu trước đó. |
| `serial_i` | 1 bit | Input | — | — | Ngõ vào dữ liệu nối tiếp 1-bit, lấy mẫu tại `posedge clk` khi `serial_valid_i == 1`. |
| `data_ready_o` | 1 bit | Output | Thanh ghi (`data_ready_q`) | `1'b0` | Cờ **Data Ready** bật mức `1` đúng 1 chu kỳ ngay sau cạnh lên thu được bit thứ 4 hợp lệ. |
| `p_data_o` | `[DATA_WIDTH-1:0]` | Output | Thanh ghi (`p_data_q`) | `{DATA_WIDTH{1'b0}}` | Từ dữ liệu song song 4-bit đã khôi phục, cập nhật cùng lúc `data_ready_o` lên `1` và giữ ổn định tới hết khung 4-bit kế tiếp. |

#### Nguyên lý gom bit nội bộ (`s2p_4bit`)
* Thanh ghi dịch tạm `shift_reg_q[DATA_WIDTH-2:0]` rộng `DATA_WIDTH - 1` bit (3 DFF cho 4-bit, không dư FF thừa).
* Tổ hợp từ hoàn chỉnh `next_word` (`[DATA_WIDTH-1:0]`):
  * `LSB_FIRST == 1`: `next_word = {serial_i, shift_reg_q}` (bit đến đầu tiên trôi dần về `[0]`, bit thứ 4 nằm ở `[3]`).
  * `LSB_FIRST == 0`: `next_word = {shift_reg_q, serial_i}` (bit đến đầu tiên trôi dần về `[3]`, bit thứ 4 nằm ở `[0]`).
* Tại mỗi `posedge clk`:
  * Mặc định `data_ready_q <= 1'b0`.
  * Khi `serial_valid_i == 1`:
    * `shift_reg_q <= LSB_FIRST ? next_word[DATA_WIDTH-1:1] : next_word[DATA_WIDTH-2:0]`.
    * Nếu `bit_cnt_q == LAST_BIT`: chốt `p_data_q <= next_word`, bật `data_ready_q <= 1'b1`, xóa `bit_cnt_q <= 0`.
    * Ngược lại: `bit_cnt_q <= bit_cnt_q + 1'b1`.

---

### 2.3. Khối 3: `converter_top` (`rtl/converter_top.v`)

Module đỉnh tích hợp `u_p2s` (`p2s_4bit`) và `u_s2p` (`s2p_4bit`) trên cùng xung nhịp `clk`.

#### Giao diện cổng (`converter_top`)
| Tên tín hiệu | Độ rộng | Hướng | Mô tả |
| :--- | :--- | :--- | :--- |
| `clk`, `rst_n` | 1 bit | Input | Xung nhịp và reset bất đồng bộ mức thấp dùng chung cho P2S & S2P. |
| `loopback_en_i` | 1 bit | Input | `1`: nối trực tiếp `tx_serial_o` → `u_s2p.serial_i` và `tx_serial_valid_o` → `u_s2p.serial_valid_i` (chế độ chuẩn của đề tài); `0`: tách độc lập kênh P2S và S2P. Chỉ đổi khi cả hai khối đang rảnh hoặc lúc reset. |
| `tx_load_i` | 1 bit | Input | Ngõ điều khiển nạp từ song song vào `u_p2s`. |
| `tx_p_data_i` | `[DATA_WIDTH-1:0]` | Input | Từ song song 4-bit nạp vào `u_p2s` (mẫu chuẩn: `4'b1101`). |
| `tx_ready_o` | 1 bit | Output | Báo `u_p2s` sẵn sàng nạp từ mới. |
| `tx_serial_valid_o` | 1 bit | Output | Khung hợp lệ của dòng bit nối tiếp phát ra từ `u_p2s`. |
| `tx_serial_o` | 1 bit | Output | Dòng bit nối tiếp phát ra từ `u_p2s` (luôn đưa ra port để quan sát trên GTKWave). |
| `tx_done_o` | 1 bit | Output | Xung báo `u_p2s` đang xuất bit thứ 4 cuối khung. |
| `rx_serial_valid_i` | 1 bit | Input | Hiệu lực bit nối tiếp ngoài cho `u_s2p` (khi `loopback_en_i == 0`). |
| `rx_serial_i` | 1 bit | Input | Dữ liệu nối tiếp ngoài cho `u_s2p` (khi `loopback_en_i == 0`). |
| `rx_data_ready_o` | 1 bit | Output | Cờ **Data Ready** từ `u_s2p` báo từ 4-bit đã khôi phục xong. |
| `rx_p_data_o` | `[DATA_WIDTH-1:0]` | Output | Từ dữ liệu 4-bit khôi phục tại `u_s2p` (khớp `4'b1101`). |

#### Giản đồ thời gian chuẩn & Phân tích căn chỉnh bit (`loopback_en_i = 1`, `LSB_FIRST = 1`, nạp `4'b1101`)
```text
Cycle            : |  1  |  2  |  3  |  4  |  5  |  6  |
Posedge #        : 0     1     2     3     4     5     6
clk              : /‾‾\__/‾‾\__/‾‾\__/‾‾\__/‾‾\__/‾‾\__/‾‾\
tx_load_i        : __/‾‾‾\_________________________________  (Nạp 4'b1101 tại cạnh lên 1)
tx_ready_o       : ‾‾‾‾‾‾\_________________/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾  (Thấp suốt Cycle 2..4; bật lại ở Cycle 5)
tx_serial_valid_o: ______/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\_________  (Định khung 4 bit hợp lệ Cycle 2..5)
tx_serial_o      : ______<  1  |  0  |  1  |  1  >_________  (4'b1101 -> b0=1, b1=0, b2=1, b3=1)
tx_done_o        : ________________________/‾‾‾‾‾\_________  (Xung done ở Cycle 5, trùng lúc tx_ready_o=1)
rx_data_ready_o  : ______________________________/‾‾‾‾‾\___  (Data Ready bật 1 chu kỳ ở Cycle 6 sau cạnh 5)
rx_p_data_o      : <            0000            ><  1101  =  (Khôi phục đúng 4'b1101 và giữ ổn định)
```
* **Giải thích Bit Alignment cho báo cáo GTKWave:**
  * Cạnh lên `1` chốt `4'b1101` vào `u_p2s`; ngay trong Cycle 2, `b0 = 1` xuất hiện trên `tx_serial_o` cùng `tx_serial_valid_o = 1`.
  * `u_s2p` lấy mẫu 4 bit lần lượt tại các cạnh lên **`2, 3, 4, 5`** (`b0=1`, `b1=0`, `b2=1`, `b3=1`).
  * Tại cạnh lên `5` (khi thu bit cuối `b3 = 1`), `u_s2p` chốt đồng thời `rx_p_data_o <= 4'b1101` và `rx_data_ready_o <= 1'b1`, do đó từ song song hoàn chỉnh xuất hiện ổn định ở Cycle 6 (trễ tổng cộng đúng **5 chu kỳ clock** tính từ cạnh nạp song song).

---

## 3. Đặc tả Tầng 1 — Core Verification: Icarus Verilog & GTKWave (`tb/verilog/`, `sim/icarus/`)

Thiết kế hoàn toàn bằng **Verilog-2001 thuần** (`reg`/`wire`, không dùng SystemVerilog `interface`/`logic`/`clocking`), đảm bảo chạy 100% trên mọi phiên bản **Icarus Verilog (`iverilog -g2001`)**.

### 3.1. Testbench chuẩn `tb/verilog/tb_converter_core.v`
* Khởi tạo đồng thời 2 instance của `converter_top`:
  * `u_dut_lsb` (`LSB_FIRST = 1` — chuẩn UART, instance chính để phân tích sóng).
  * `u_dut_msb` (`LSB_FIRST = 0` — chuẩn SPI, đối chứng thứ tự bit ngược lại).
* **5 kịch bản kiểm thử tự động (Self-checking):**
  1. **Directed Reference Test (`4'b1101`):** Đúng yêu cầu đề bài — nạp `4'b1101`, in bảng theo dõi từng chu kỳ (`Cycle`, `load`, `serial_valid`, `serial_out`, `s2p_cnt`, `data_ready`, `rx_p_data`) ra console và kiểm tra cả `u_dut_lsb` lẫn `u_dut_msb` đều khôi phục đúng `4'b1101` tại đúng chu kỳ thứ 5 sau cạnh nạp.
  2. **Exhaustive Loopback (`4'h0`..`4'hF`):** Quét toàn bộ 16 tổ hợp 4-bit có chu kỳ nghỉ xen kẽ.
  3. **Back-to-Back Streaming (0-bubble):** Giữ `tx_load_i = 1` liên tục nạp nối tiếp 16 từ không khoảng trống, kiểm chứng `tx_ready_o` điều tiết đúng mỗi 4 chu kỳ/từ.
  4. **Independent Full-Duplex & Bit-Gap (`loopback_en_i = 0`):** P2S phát một từ trong khi S2P thu chuỗi nối tiếp rời rạc có chèn `rx_serial_valid_i = 0` giữa các bit.
  5. **Mid-Frame Async Reset Recovery:** Ngắt `rst_n = 0` khi đang dịch dở bit thứ 2, xác nhận `rx_data_ready_o` không phát xung giả, sau đó nạp lại `4'b1101` thành công.
* **Xuất dạng sóng & Kết luận:**
  * Ghi file `sim/icarus/converter_core.vcd` qua `$dumpfile` / `$dumpvars`.
  * Tổng kết `PASS` / `FAIL`; trả mã lỗi khác `0` (`$finish(1)`) nếu có bất kỳ sai lệch nào.

### 3.2. Script chạy & Cấu hình GTKWave (`sim/icarus/`)
* `sim/icarus/run_icarus.ps1` (Windows PowerShell) và `sim/icarus/run_icarus.sh` (Linux/macOS/Git Bash):
  * Chạy `iverilog -g2001 -Wall -o sim/icarus/converter_core.vvp rtl/p2s_4bit.v rtl/s2p_4bit.v rtl/converter_top.v tb/verilog/tb_converter_core.v`
  * Chạy `vvp sim/icarus/converter_core.vvp` và tùy chọn mở `gtkwave sim/icarus/converter_core.vcd sim/icarus/signals.gtkw`.
* `sim/icarus/signals.gtkw`: Chia sẵn 4 nhóm tín hiệu trực quan (`1_Clock_Reset`, `2_P2S_Parallel_Load`, `3_Serial_Link_Alignment`, `4_S2P_Data_Ready_Output`) phóng sẵn vào khung truyền `4'b1101`.

---

## 4. Đặc tả Tầng 2 — Bonus Verification (`tb/common/`, `tb/uvm/`, `sim/vivado/`, `sim/modelsim/`)

Dùng lại nguyên vẹn `rtl/p2s_4bit.v`, `rtl/s2p_4bit.v`, `rtl/converter_top.v` để mở rộng kiểm chứng công nghiệp.

### 4.1. SystemVerilog Interface & SVA (`tb/common/converter_if.sv`)
* **Port:** `converter_if (input logic clk)`; tín hiệu `logic rst_n` nằm nội bộ kèm task `apply_reset(int unsigned num_cycles = 2)` để tránh lỗi xung đột *continuous vs procedural assignment* khi tiêm reset từ UVM.
* **Clocking Blocks chống Delta-Cycle Race:**
  * `drv_cb @(posedge clk)`: `default input #1step output #1ns;` (Driver đọc `vif.drv_cb.*`, lái `vif.drv_cb.* <= ...`; xóa `valid/load` về `0` ngay khi `!vif.rst_n`).
  * `mon_cb @(posedge clk)`: `default input #1step;` (Monitor lấy mẫu vùng Preponed đồng nhất giữa `xsim`, ModelSim và Questa).
* **Assertions (bọc trong `` `ifdef ENABLE_SVA ``, dùng `assert property` để tương thích Vivado `xsim`):**
  1. **TX Hold Stability (`disable iff (!rst_n)`):** `(tx_load_i && !tx_ready_o) |=> (tx_load_i && $stable(tx_p_data_i))`.
  2. **Reset State:** `!rst_n |-> (!tx_serial_valid_o && !tx_done_o && !rx_data_ready_o && tx_ready_o)`.
  3. **P2S 4-Bit Frame (`disable iff (!rst_n)`):** `(tx_load_i && tx_ready_o) |=> (tx_serial_valid_o && !tx_done_o)[*3] ##1 (tx_serial_valid_o && tx_done_o && tx_ready_o)`.
  4. **Done Implies Valid (`disable iff (!rst_n)`):** `tx_done_o |-> tx_serial_valid_o`.
  5. **S2P Data Ready Pulse & Data Hold (`disable iff (!rst_n)`):** `rx_data_ready_o |=> !rx_data_ready_o` và `($past(rst_n) && !rx_data_ready_o) |-> $stable(rx_p_data_o)`.
  6. **No X/Z When Valid (`disable iff (!rst_n)`):** `(tx_serial_valid_o |-> !$isunknown(tx_serial_o))` và `(rx_data_ready_o |-> !$isunknown(rx_p_data_o))`.

### 4.2. Kiến trúc Môi trường UVM 1.2 (`tb/uvm/`)
| Thành phần | Vai trò chính |
| :--- | :--- |
| `conv_env_cfg` | Nhận `lsb_first` (chỉ đọc từ elaboration parameter `LSB_FIRST` của `tb_top_uvm` qua `uvm_config_db`), cùng `loopback_en` và `s2p_active`. |
| `p2s_seq_item` / `p2s_driver` / `p2s_monitor` / `p2s_agent` | Lái `tx_load_i`/`tx_p_data_i` (`idle_cycles [0:4]`), thu `ap_in` (từ nạp song song) và `ap_out` (4 bit gom từ `tx_serial_o`); tự giải phóng `item_done()` an toàn khi gặp `!vif.rst_n`. |
| `s2p_seq_item` / `s2p_driver` / `s2p_monitor` / `s2p_agent` | Phát chuỗi bit kèm `bit_gap[0..3]` khi `loopback_en == 0`; monitor theo dõi `loopback_en_i ? tx_serial_* : rx_serial_*` (`ap_in` kèm `bit_gap`) và `rx_p_data_o` khi `rx_data_ready_o` (`ap_out`). |
| `conv_scoreboard` | Đối chiếu 3 luồng: (1) P2S parallel in vs serial out; (2) S2P serial in vs parallel out; (3) End-to-end TX in vs RX out khi `loopback_en_i == 1`; tự dọn queue dở khi `rst_n == 0` và kiểm tra rỗng tại `check_phase`. |
| `conv_coverage` | Nhận từ `p2s_monitor.ap_in`, `s2p_monitor.ap_in`, `s2p_monitor.ap_out` để đo đủ 16 giá trị `4'h0..4'hF` (đặc biệt bin riêng cho `4'b1101` và góc `0, F, 5, A`), back-to-back, `bit_gap > 0`, và `loopback_en_i = 0/1`. |
| `conv_tests.svh` | Đặt `phase_done.set_drain_time(this, 100ns)` ở base test; gồm 5 test: `conv_sanity_test` (ưu tiên `4'b1101` + đủ `0..F`), `conv_back2back_test`, `conv_random_indep_test`, `conv_loopback_reset_test`, và `conv_full_cov_test` (chuyển chế độ khi rảnh, đạt 100% coverage trong 1 lần chạy). |

---

## 5. Cấu trúc thư mục & Bảng luồng chạy công cụ

```text
vlsi-1/
├── rtl/                                # RTL Verilog-2001 dùng chung cho cả 2 tầng
│   ├── p2s_4bit.v
│   ├── s2p_4bit.v
│   └── converter_top.v
├── tb/
│   ├── verilog/                        # [Tầng 1 - Core] Verilog-2001 thuần cho Icarus Verilog
│   │   └── tb_converter_core.v
│   ├── common/                         # [Tầng 2 - Bonus] SV Interface & SVA
│   │   └── converter_if.sv
│   └── uvm/                            # [Tầng 2 - Bonus] UVM 1.2 Package & Testbench
│       ├── conv_pkg.sv
│       ├── conv_env_cfg.svh
│       ├── p2s_seq_item.svh
│       ├── p2s_driver.svh
│       ├── p2s_monitor.svh
│       ├── p2s_agent.svh
│       ├── s2p_seq_item.svh
│       ├── s2p_driver.svh
│       ├── s2p_monitor.svh
│       ├── s2p_agent.svh
│       ├── conv_scoreboard.svh
│       ├── conv_coverage.svh
│       ├── conv_env.svh
│       ├── conv_sequences.svh
│       ├── conv_tests.svh
│       └── tb_top_uvm.sv
├── sim/
│   ├── icarus/                         # [Tầng 1 - Core] Icarus Verilog + GTKWave
│   │   ├── run_icarus.ps1
│   │   ├── run_icarus.sh
│   │   └── signals.gtkw
│   ├── vivado/                         # [Tầng 2 - Bonus] Mô phỏng Vivado xsim (Core + UVM)
│   │   ├── run_sim_core.tcl
│   │   └── run_sim_uvm.tcl
│   ├── modelsim/                       # [Tầng 2 - Bonus] ModelSim / Questa
│   │   ├── run_core.do
│   │   └── run_uvm.do
│   └── asic/                           # [ASIC] Runner SkyWater 130nm (Semi-Custom + Full-Custom)
│       ├── run_vm_asic.ps1
│       └── run_vm_asic.sh
├── asic/                               # [ASIC] SkyWater 130nm Semi-Custom, Phase 5 & Full-Custom
└── docs/
    ├── superpowers/specs/
    │   └── 2026-12-03-4bit-piso-sipo-design.md
    ├── report/images/
    └── README.md
```

| Tầng | Công cụ & Script | Input biên dịch | Output mong đợi |
| :--- | :--- | :--- | :--- |
| **Tầng 1 (Core)** | **Icarus Verilog + GTKWave:** `sim/icarus/run_icarus.ps1` / `.sh` | `rtl/*.v`, `tb/verilog/tb_converter_core.v` (`iverilog -g2001 -Wall`) | In bảng chu kỳ truyền `4'b1101`, `PASS` toàn bộ 5 suites thuần LSB-first, xuất `converter_core.vcd` mở sẵn với `signals.gtkw`. |
| **Tầng 2 (Bonus)** | **ModelSim Free / Vivado Core:** `run_core.do`, `run_sim_core.tcl` | `rtl/*.v`, `tb/verilog/tb_converter_core.v` | Chạy lại chính testbench chuẩn đề bài trên ModelSim Student và Vivado `xsim` với `0` lỗi. |
| **Tầng 2 (Bonus)** | **Vivado UVM 1.2 + SVA:** `sim/vivado/run_sim_uvm.tcl` | `rtl/*.v`, `tb/common/converter_if.sv`, `tb/uvm/conv_pkg.sv`, `tb/uvm/tb_top_uvm.sv` (`-i tb/uvm -d ENABLE_SVA`) | Chạy đủ 5 UVM tests thuần LSB-first; `UVM_ERROR = 0`, `UVM_FATAL = 0`, `conv_full_cov_test` đạt coverage 100%. |
| **Tầng 2 (Bonus)** | **Questa / ModelSim SE UVM 1.2:** `sim/modelsim/run_uvm.do` | `rtl/*.v`, `tb/common/converter_if.sv`, `tb/uvm/conv_pkg.sv`, `tb/uvm/tb_top_uvm.sv` (`+incdir+tb/uvm +define+ENABLE_SVA`) | Chạy đủ 5 UVM tests, `UVM_ERROR = 0`, coverage 100%. |
| **ASIC Sky130** | **Semi-Custom + Full-Custom Runner:** `sim/asic/run_vm_asic.ps1` / `.sh` | `rtl/*.v`, `asic/constraints/converter_top.sdc`, `asic/{semi_custom,verify,full_custom}/*` | Semi-Custom `DRC=0 / LVS=Match / LEC_PASS / STA_PASS / GLS 760/760 PASS` + Full-Custom `10/10 cells DRC=0 & LVS=Match / ngspice PEX PASS` + ảnh GDSII PNG. |

---

## 6. Tiêu chí nghiệm thu (Acceptance Criteria)
1. **Đúng trọng tâm đề bài (Tầng 1 Core):** Biên dịch sạch bằng `iverilog -g2001 -Wall`, có tín hiệu `load_i` ở P2S, `data_ready_o` ở S2P, chứng minh truyền nhận trực tiếp từ mẫu **`4'b1101`** (và đủ 16 giá trị `4'h0..4'hF`), kèm file `.vcd`/`.gtkw` và hướng dẫn phân tích bit alignment & clock synchronization theo *Weste & Harris*.
2. **Chất lượng RTL dùng chung:** Không latch ẩn, không combinational loop, không dư FF hằng số, hoạt động chuẩn LSB-first (`DATA_WIDTH = 4`).
3. **Điểm cộng nâng cao (Tầng 2 Bonus & ASIC Sky130):** Đầy đủ SVA (6 nhóm luật), UVM 1.2 (5 testcases đạt 100% functional coverage trong `conv_full_cov_test`), cùng trọn bộ luồng ASIC Semi-Custom & Full-Custom SkyWater 130nm (không dùng FPGA).
4. **Rà soát cú pháp tĩnh:** Do máy hiện chưa cài sẵn `iverilog`/`gtkwave`/`vivado`/`vsim`, toàn bộ mã nguồn và script phải tuân thủ nghiêm ngặt chuẩn IEEE 1364-2001 (Tầng 1) và IEEE 1800-2017 / UVM 1.2 (Tầng 2) kèm hướng dẫn cài nhanh `iverilog` + `gtkwave` trên Windows trong `docs/README.md`.

---

## 7. Cập nhật Kiến trúc Cố định LSB-First & Full-Custom CMOS SkyWater 130nm (`2026-12-08`)

1. **Cố định duy nhất thứ tự bit LSB-first (`UART-style`):**
   - Loại bỏ hoàn toàn tham số `LSB_FIRST` khỏi `p2s_4bit`, `s2p_4bit`, `converter_top`, testbench Core (`tb_converter_core.v`), UVM (`tb/uvm/*`) và các script EDA (`sim/vivado/`, `sim/modelsim/`).
   - Toàn bộ thiết kế chỉ giữ `parameter DATA_WIDTH = 4`: `p2s_4bit` luôn dịch phải xuất `shift_reg_q[0]` (`b0 -> b1 -> b2 -> b3`), `s2p_4bit` luôn ghép `next_word = {serial_i, shift_reg_q}`.
2. **Full-Custom CMOS Layout toàn bộ `converter_top` (`asic/full_custom/`):**
   - Công nghệ: **SkyWater 130nm (`sky130A`, $V_{DD} = 1.8\text{ V}$)**, sử dụng linh kiện nguyên thủy `sky130_fd_pr__nfet_01v8` / `pfet_01v8`, pitch nguồn chuẩn `4.00 µm` (`VGND` tại `y = 0`, `VPWR` tại `y = 4.00 µm`, 7 rãnh `met2`).
   - **Thư viện Leaf Cells (7 cells):** `cmos_inv`, `cmos_nand2`, `cmos_nor2` ($W_p = 1.50\,\mu\text{m}$ nối tiếp, $W_n = 0.50\,\mu\text{m}$ song song), `cmos_tri_inv`, `cmos_mux2`, `cmos_dffr`, `bitslice_1bit`.
   - **Cấp Macro & Top-Level (Compact Core):** `p2s_4bit` (4 × `bitslice_1bit` + 3 × `cmos_dffr` + logic điều khiển), `s2p_4bit` (7 × `bitslice_1bit` + 3 × `cmos_dffr` + logic điều khiển), và `converter_top` (`u_p2s` + `u_s2p` + 2 × `cmos_mux2` loopback MUX, đủ 15 cổng gồm 13 tín hiệu + `VPWR`/`VGND`).
   - **Tiêu chí Signoff Full-Custom:** Mọi cell và macro đều đạt **Magic DRC = 0**, **Netgen LVS = `Circuits match uniquely`**, mô phỏng **`ngspice` hậu layout (`converter_top.pex.spice`)** tại `tt 25°C 1.80 V`, `100 MHz`, tải `10 fF` kiểm chứng reset, loopback **`4'b1101`**, `loopback_en_i = 0` và mid-frame reset recovery, kèm ảnh chụp GDSII xuất bởi `klayout -b`.
