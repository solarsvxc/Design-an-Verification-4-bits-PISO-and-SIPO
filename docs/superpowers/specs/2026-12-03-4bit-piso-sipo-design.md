# Design Specification: 4-bit Parallel-to-Serial (PISO) and Serial-to-Parallel (SIPO) Converter — RTL, Semi-Custom & Full-Custom on SkyWater 130nm

**Ngày cập nhật:** 2026-12-03  
**Dự án:** `vlsi-1` — Thiết kế, kiểm chứng và đối chiếu PPA bộ chuyển đổi dữ liệu 4-bit song song $\leftrightarrow$ nối tiếp qua 3 luồng: **Digital RTL**, **Semi-Custom ASIC** và **Full-Custom CMOS** trên công nghệ **SkyWater 130nm (`sky130A`)**.  
**Môi trường thực thi:** Máy chủ Windows (`e:\Project\vlsi-1`) kết nối qua SSH + VMware Shared Folder (`/mnt/hgfs/...`) tới máy ảo Linux chạy bộ công cụ **`IIC-OSIC-TOOLS`**.

---

## 1. Mục tiêu & Phạm vi thiết kế

Dự án xây dựng hệ thống chuyển đổi dữ liệu số đồng bộ **4-bit Parallel-to-Serial (PISO)** và **4-bit Serial-to-Parallel (SIPO)** xuyên suốt **3 phương pháp thiết kế vi mạch** nhằm vừa đảm bảo tính đầy đủ về giao thức hệ thống số, vừa thực hiện đối chiếu vật lý **PPA (Power, Performance, Area)** trực tiếp trên tiến trình **SkyWater 130nm ($V_{DD} = 1.8\text{ V}$)**:

1. **Luồng 1 — Digital RTL & Verification (`rtl/`, `tb/`):**
   * Thiết kế RTL chuẩn **Verilog-2001 (IEEE 1364-2001)** tổng hợp được, kiểm tra tĩnh bằng **`Verilator`** (`--lint-only -Wall`) và kiểm chứng tự động bằng **`Icarus Verilog`** (`iverilog -g2012`) + **`GTKWave`**.
2. **Luồng 2 — Semi-Custom ASIC Flow (`asic/semi_custom/`):**
   * Tổng hợp logic và đặt dây tự động (*RTL-to-GDSII*) dựa trên thư viện cell chuẩn mật độ cao **`sky130_fd_sc_hd`** bằng **`Yosys` + `OpenROAD` / `LibreLane` (OpenLane 2)**.
   * Kiểm chứng vật lý & ký sinh bằng **`Magic`** (DRC + trích xuất SPICE có RC ký sinh), **`Netgen`** (LVS), **`OpenSTA`** (Static Timing Analysis) và **`ngspice`** (mô phỏng hậu layout với bộ giải `KLU`).
3. **Luồng 3 — Full-Custom CMOS Flow (`asic/full_custom/`):**
   * Tự thiết kế thư viện cell CMOS tĩnh mức transistor từ linh kiện nguyên thủy **`sky130_fd_pr__nfet_01v8` / `pfet_01v8`** trên **`Xschem`** và vẽ layout đa giác ghép sát hàng ngang (*abutment*) trên **`Magic`**.
   * Kiểm chứng từng cấp phân cấp bằng **`Magic`** (DRC = 0), **`Netgen`** (LVS sạch) và **`ngspice`** (mô phỏng Pre-layout & Post-layout kèm RC ký sinh).

### Kiến trúc phân tách 2 lớp mạch
Để so sánh công bằng 1-đối-1 giữa Full-Custom và Semi-Custom mà vẫn giữ trọn giao thức bắt tay công nghiệp ở mức hệ thống, mạch được tổ chức thành 2 lớp:
* **Lớp 1 — Bit-Slice Datapath Core (`bitslice_1bit` $\rightarrow$ `piso_core_4bit`, `sipo_core_4bit`, `loopback_core_4bit`):** Mạch lõi dịch thanh ghi 4-bit LSB-first cấu trúc lặp đều (tổng cộng 8 MUX 2:1 + 8 DFF có reset bất đồng bộ mức thấp). Được hiện thực đầy đủ trên **cả 3 luồng (RTL, Semi-Custom, Full-Custom)** làm đối tượng chuẩn để đo đạc và so sánh PPA 1-đối-1.
* **Lớp 2 — Handshake System (`piso_4bit`, `sipo_4bit`, `converter_top`):** Hệ thống hoàn chỉnh có giao thức bắt tay `valid`/`ready` truyền liên tiếp không chu kỳ trễ (*0-bubble back-to-back*), tham số hóa `DATA_WIDTH` (mặc định `4`) và `LSB_FIRST` (`1`/`0`), xung báo hoàn tất `done_o`, thanh ghi chốt ổn định `rx_p_data_o` và chọn chế độ độc lập / nối vòng (`loopback_en_i`). Được hiện thực trên **Luồng 1 (RTL)** và **Luồng 2 (Semi-Custom RTL-to-GDSII)**.

---

## 2. Đặc tả Lớp 1: Bit-Slice Datapath Core (RTL, Semi-Custom & Full-Custom)

Toàn bộ các khối Lớp 1 hoạt động trên một miền xung nhịp kích cạnh lên (`posedge clk`) và reset bất đồng bộ tích cực mức thấp (`rst_n == 0`). Ở tầng vật lý (`Magic`/`Xschem`/`SPICE`), mỗi khối có thêm 2 chân nguồn `VPWR` ($1.8\text{ V}$) và `VGND` ($0\text{ V}$).

### 2.1. Ô cơ sở 1-bit: `bitslice_1bit` (`rtl/bitslice_1bit.v`)
| Tên tín hiệu | Độ rộng | Hướng | Mô tả hành vi |
| :--- | :--- | :--- | :--- |
| `clk` | 1 bit | Input | Xung nhịp hệ thống (`posedge clk`). |
| `rst_n` | 1 bit | Input | Reset bất đồng bộ mức thấp (`0` $\rightarrow$ `q_o <= 1'b0`). |
| `sel_i` | 1 bit | Input | Chân chọn của MUX 2:1 (`0`: chọn `in0_i`; `1`: chọn `in1_i`). |
| `in0_i` | 1 bit | Input | Ngõ vào dữ liệu kênh 0 của MUX. |
| `in1_i` | 1 bit | Input | Ngõ vào dữ liệu kênh 1 của MUX. |
| `q_o` | 1 bit | Output | Ngõ ra thanh ghi DFF (`q_o <= sel_i ? in1_i : in0_i` tại `posedge clk`). |

### 2.2. Lõi PISO 4-bit: `piso_core_4bit` (`rtl/piso_core_4bit.v`)
Ghép 4 khối `bitslice_1bit` (`slice[3:0]`) theo cấu trúc dịch phải LSB-first:
* **Inputs:** `clk`, `rst_n`, `load_i`, `p_data_i[3:0]`.
* **Output:** `s_data_o`.
* **Kết nối nội bộ:**
  * Với mọi `i = 0..3`: `sel_i = load_i`, `in1_i = p_data_i[i]`.
  * Kênh dịch (`in0_i` khi `load_i == 0`): `slice[3].in0_i = 1'b0` (nối `VGND`), `slice[2].in0_i = q[3]`, `slice[1].in0_i = q[2]`, `slice[0].in0_i = q[1]`.
  * Ngõ ra nối tiếp: `s_data_o = q[0]`. Ngay sau cạnh lên nạp (`load_i = 1`), `s_data_o` xuất `p_data_i[0]`; ở 3 cạnh lên kế tiếp (`load_i = 0`), lần lượt xuất `p_data_i[1]`, `p_data_i[2]`, `p_data_i[3]`; sau đó tự động dịch bit `0` ra ngoài khi rảnh mà không cần thêm cổng điều khiển phụ.

### 2.3. Lõi SIPO 4-bit: `sipo_core_4bit` (`rtl/sipo_core_4bit.v`)
Ghép 4 khối `bitslice_1bit` (`slice[3:0]`) thu nối tiếp LSB-first có giữ trạng thái:
* **Inputs:** `clk`, `rst_n`, `shift_en_i`, `s_data_i`.
* **Output:** `p_data_o[3:0]`.
* **Kết nối nội bộ:**
  * Với mọi `i = 0..3`: `sel_i = shift_en_i`, `in0_i = q[i]` (tự hồi tiếp giữ nguyên dữ liệu khi `shift_en_i == 0`, tránh dùng clock-gating gây xung nhọn trên mạch custom).
  * Kênh dịch (`in1_i` khi `shift_en_i == 1`): `slice[3].in1_i = s_data_i`, `slice[2].in1_i = q[3]`, `slice[1].in1_i = q[2]`, `slice[0].in1_i = q[1]`.
  * Ngõ ra song song: `p_data_o[3:0] = q[3:0]`. Sau 4 chu kỳ `shift_en_i == 1`, bit đến đầu tiên nằm tại `p_data_o[0]` và bit thứ 4 nằm tại `p_data_o[3]`.

### 2.4. Lõi nối vòng đối chiếu PPA: `loopback_core_4bit` (`rtl/loopback_core_4bit.v`)
* **Inputs:** `clk`, `rst_n`, `load_i`, `shift_en_i`, `p_data_i[3:0]`.
* **Outputs:** `s_data_o`, `p_data_o[3:0]`.
* **Kết nối:** Ghép `u_piso_core` (`piso_core_4bit`) nối trực tiếp `s_data_o` vào `s_data_i` của `u_sipo_core` (`sipo_core_4bit`). Tổng cấu trúc gồm đúng **8 `bitslice_1bit` (8 MUX 2:1 + 8 DFFR)**.

---

## 3. Đặc tả Lớp 2: Hệ thống Bắt tay Hoàn chỉnh (RTL & Semi-Custom)

Các module Lớp 2 viết bằng **Verilog-2001 nghiêm ngặt** (dùng `function integer clog2` nội bộ thay cho `$clog2`).

### 3.1. Khối `piso_4bit` (`rtl/piso_4bit.v`)
* **Tham số:** `DATA_WIDTH = 4` ($\ge 2$), `LSB_FIRST = 1` (`1`: xuất `p_data_i[0]` trước; `0`: xuất `p_data_i[DATA_WIDTH-1]` trước).
* **Inputs:** `clk`, `rst_n`, `p_valid_i`, `p_data_i[DATA_WIDTH-1:0]`.
* **Outputs:**
  * `p_ready_o` (tổ hợp từ FF: `~active_q || (bit_cnt_q == LAST_BIT)`, sau reset bằng `1'b1`, không phụ thuộc tổ hợp vào `p_valid_i`).
  * `s_valid_o` (thanh ghi, sau reset bằng `1'b0`, giữ `1` suốt 4 chu kỳ xuất khung 4-bit hoặc `4*N` chu kỳ khi nạp `N` từ back-to-back).
  * `s_data_o` (nối từ bit đầu của `shift_reg_q`, về `0` khi rảnh).
  * `done_o` (tổ hợp từ FF: `active_q && (bit_cnt_q == LAST_BIT)`, xung mức `1` đúng 1 chu kỳ tại bit cuối cùng của khung).
* **Nguyên lý:** Dùng duy nhất thanh ghi `shift_reg_q[DATA_WIDTH-1:0]` (không tạo FF hằng số thừa). Khi `p_valid_i && p_ready_o` (kể cả tại chu kỳ `LAST_BIT` của từ trước): nạp `shift_reg_q <= p_data_i`, `bit_cnt_q <= 0`, `active_q <= 1'b1`, `s_valid_q <= 1'b1`. Ở 3 chu kỳ tiếp theo: dịch phải (`{1'b0, shift_reg_q[DATA_WIDTH-1:1]}`) nếu `LSB_FIRST==1` hoặc dịch trái (`{shift_reg_q[DATA_WIDTH-2:0], 1'b0}`) nếu `LSB_FIRST==0`, tăng `bit_cnt_q`. Tại `LAST_BIT` nếu `!p_valid_i`: xóa `active_q`, `s_valid_q`, `bit_cnt_q` và `shift_reg_q` về `0`.

### 3.2. Khối `sipo_4bit` (`rtl/sipo_4bit.v`)
* **Tham số:** `DATA_WIDTH = 4` ($\ge 2$), `LSB_FIRST = 1`.
* **Inputs:** `clk`, `rst_n`, `s_valid_i`, `s_data_i`.
* **Outputs:**
  * `p_valid_o` (thanh ghi, xung mức `1` đúng 1 chu kỳ ngay sau cạnh lên thu được bit thứ 4 hợp lệ).
  * `p_data_o[DATA_WIDTH-1:0]` (thanh ghi chốt từ hoàn chỉnh và **giữ ổn định** cho tới khi hoàn tất khung 4-bit kế tiếp hoặc reset).
* **Nguyên lý:** Dùng thanh ghi tạm `shift_reg_q[DATA_WIDTH-2:0]` (`DATA_WIDTH - 1` bit, tránh dư FF). Tổ hợp `next_word = LSB_FIRST ? {s_data_i, shift_reg_q} : {shift_reg_q, s_data_i}`. Khi `s_valid_i == 1`: cập nhật `shift_reg_q`, nếu `bit_cnt_q == LAST_BIT` thì chốt `p_data_q <= next_word`, bật `p_valid_q <= 1'b1` và xóa `bit_cnt_q <= 0`; ngược lại tăng `bit_cnt_q`. Khi `s_valid_i == 0`: giữ nguyên `shift_reg_q`, `bit_cnt_q`, `p_data_q`, còn `p_valid_q` luôn tự về `0`.

### 3.3. Khối đỉnh `converter_top` (`rtl/converter_top.v`)
* **Tham số:** `DATA_WIDTH = 4`, `LSB_FIRST = 1` (truyền xuống `u_piso` và `u_sipo`).
* **Inputs:** `clk`, `rst_n`, `loopback_en_i`, `tx_p_valid_i`, `tx_p_data_i[DATA_WIDTH-1:0]`, `rx_s_valid_i`, `rx_s_data_i`.
* **Outputs:** `tx_p_ready_o`, `tx_s_valid_o`, `tx_s_data_o`, `tx_done_o`, `rx_p_valid_o`, `rx_p_data_o[DATA_WIDTH-1:0]`.
* **Chế độ nối vòng:** Mux ngõ vào `u_sipo` nhận `(loopback_en_i ? tx_s_valid_o : rx_s_valid_i)` và `(loopback_en_i ? tx_s_data_o : rx_s_data_i)`. `loopback_en_i` chỉ thay đổi khi cả 2 khối đang rảnh hoặc trong lúc reset.

#### Giản đồ thời gian chuẩn (`converter_top`, Loopback, `LSB_FIRST = 1`, nạp `4'b1011`)
```text
Cycle      : |  1  |  2  |  3  |  4  |  5  |  6  |
Posedge #  : 0     1     2     3     4     5     6
clk        : /‾‾\__/‾‾\__/‾‾\__/‾‾\__/‾‾\__/‾‾\__/‾‾\
tx_p_valid : __/‾‾‾\_________________________________  (Bắt tay nạp 4'b1011 tại cạnh lên 1)
tx_p_ready : ‾‾‾‾‾‾\_________________/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾  (Thấp suốt Cycle 2..4; bật lại ở Cycle 5)
tx_s_valid : ______/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\_________  (Hợp lệ 4 chu kỳ Cycle 2..5, lấy mẫu tại cạnh 2..5)
tx_s_data  : ______<  1  |  1  |  0  |  1  >_________  (b0=1, b1=1, b2=0, b3=1; về 0 khi rảnh)
tx_done_o  : ________________________/‾‾‾‾‾\_________  (Xung done ở Cycle 5, trùng lúc tx_p_ready bật lại)
rx_p_valid : ______________________________/‾‾‾‾‾\___  (Xung valid 1 chu kỳ ở Cycle 6 ngay sau cạnh 5)
rx_p_data  : <            0000            ><  1011  =  (Cập nhật 4'b1011 sau cạnh 5 và giữ ổn định)
```

---

## 4. Đặc tả Kiểm chứng Số (`Verilator` + `Icarus Verilog` + `GTKWave`)

Do loại bỏ Vivado/UVM để tối ưu tài nguyên máy ảo Linux, toàn bộ kiểm chứng RTL sử dụng công cụ mã nguồn mở gọn nhẹ trong `IIC-OSIC-TOOLS`:

1. **Kiểm tra tĩnh (`Verilator` Lint):**
   * Chạy `verilator --lint-only -Wall` trên toàn bộ `rtl/*.v` cho cả cấu hình `LSB_FIRST=1` và `LSB_FIRST=0`. Yêu cầu `0` lỗi, `0` cảnh báo.
2. **Bộ giám sát giao thức di động (`tb/common/converter_checker.sv`):**
   * Viết bằng SystemVerilog tương thích 100% với `iverilog -g2012` (dùng logic theo dõi trạng thái mỗi `posedge clk` thay cho cú pháp sequence `|=> [*3]` vốn không hỗ trợ trên Icarus), tự động báo `$fatal(1, ...)` nếu vi phạm bất kỳ điều kiện nào trong 6 quy tắc:
     1. **TX Handshake Stability:** Khi `tx_p_valid_i && !tx_p_ready_o` và không reset, chu kỳ kế tiếp phải giữ nguyên `tx_p_valid_i == 1` và `tx_p_data_i` ổn định.
     2. **Reset Values:** Khi `!rst_n`, bắt buộc `!tx_s_valid_o && !tx_done_o && !rx_p_valid_o && tx_p_ready_o`.
     3. **PISO Frame & Done:** Sau mỗi bắt tay `tx_p_valid_i && tx_p_ready_o`, đúng 3 chu kỳ tiếp theo `tx_s_valid_o == 1 && tx_done_o == 0`, và chu kỳ thứ 4 `tx_s_valid_o == 1 && tx_done_o == 1 && tx_p_ready_o == 1`.
     4. **PISO Done Implies Valid:** `tx_done_o == 1` bắt buộc kèm `tx_s_valid_o == 1`.
     5. **SIPO Pulse & Data Hold:** `rx_p_valid_o` không bao giờ giữ mức `1` hai chu kỳ liên tiếp; khi `!rx_p_valid_o` (sau khi đã thoát reset) thì `rx_p_data_o` không đổi.
     6. **Known Value Check:** Không có bit `X`/`Z` trên các tín hiệu điều khiển sau reset, cũng như trên `tx_s_data_o` (khi `tx_s_valid_o`) và `rx_p_data_o` (khi `rx_p_valid_o`).
3. **Hai Testbench tự kiểm tra (`tb/sv/`):**
   * `tb/sv/tb_core_sv.sv`: Kiểm chứng `bitslice_1bit`, `piso_core_4bit`, `sipo_core_4bit` và `loopback_core_4bit` (quét đủ 16 mẫu `4'h0..4'hF`, kiểm tra giữ dữ liệu khi `shift_en_i=0`, nạp liên tiếp back-to-back, reset bất đồng bộ; xuất `core_sv.vcd`).
   * `tb/sv/tb_converter_sv.sv`: Khởi tạo đồng thời 2 instance của `converter_top` (`LSB_FIRST = 1` và `LSB_FIRST = 0`) gắn kèm `converter_checker`, chạy đủ **5 Test Suites**: (1) Exhaustive 16 giá trị `0..15` loopback, (2) Back-to-back 20 từ không chu kỳ nghỉ, (3) TX/RX độc lập (`loopback_en_i = 0`), (4) Chèn khoảng nghỉ ngẫu nhiên giữa các bit nối tiếp (`rx_s_valid_i = 0`), (5) Reset giữa khung đang dịch rồi phục hồi; xuất `converter_sv.vcd` và kết luận `PASS` / `$fatal`.

---

## 5. Đặc tả Luồng 2: Semi-Custom ASIC Flow (`asic/semi_custom/`)

* **PDK & Standard Cell Library:** `sky130A`, thư viện `sky130_fd_sc_hd` ($V_{DD} = 1.8\text{ V}$, chiều cao track chuẩn $2.72\,\mu\text{m}$).
* **Công cụ tổng hợp & PnR:** `LibreLane` / `OpenLane 2` (`Yosys` + `OpenROAD` + `OpenSTA` + `Magic` + `Netgen`) điều khiển bằng cấu hình JSON/YAML tái lập được.
* **Hai đích vật lý độc lập:**
  1. **`loopback_core_4bit` (`asic/semi_custom/loopback_core_4bit/`):** Chu kỳ clock ràng buộc `10.0 ns` (100 MHz) phục vụ đối chiếu trực tiếp với Full-Custom; xuất layout `.gds`/`.mag`, gate-level Verilog `.nl.v`, SPEF, báo cáo diện tích/timing/power từ `OpenSTA` và trích xuất netlist SPICE ký sinh RC từ `Magic`.
  2. **`converter_top` (`asic/semi_custom/converter_top/`):** Chu kỳ clock ràng buộc `10.0 ns` (100 MHz), hoàn thiện toàn bộ quy trình RTL-to-GDSII cho hệ thống có bắt tay hoàn chỉnh.
* **Tiêu chuẩn Signoff Semi-Custom:**
  * `OpenSTA`: Setup WNS $\ge 0\text{ ns}$, Hold WNS $\ge 0\text{ ns}$ trên các góc chuẩn của `LibreLane`.
  * `Magic` DRC: `0` lỗi; Antenna violation: `0` lỗi.
  * `Netgen` LVS: `Circuits match uniquely` giữa layout trích xuất từ `Magic` và netlist cổng của `Yosys`/`OpenROAD`.
  * `ngspice` Post-layout (`loopback_core_4bit`): Chạy mô phỏng transient với netlist `.pex.spice` (bao gồm tụ và điện trở ký sinh trích xuất từ `Magic` kèm thư viện `sky130.lib.spice` góc `tt`, $25^\circ\text{C}$, $1.8\text{ V}$, bật `option klu`), xác nhận truyền đúng các từ mẫu (`4'b1011`, `4'b0101`, `4'b1111`, `4'b0000`) và đo các chỉ số PPA thực tế.

---

## 6. Đặc tả Luồng 3: Full-Custom CMOS Flow (`asic/full_custom/`)

### 6.1. Quy ước thiết kế vật lý chung (Pitch & Abutment)
* **Linh kiện MOSFET:** `sky130_fd_pr__pfet_01v8` ($L = 0.15\,\mu\text{m}$, $W_p = 1.00\,\mu\text{m}$) và `sky130_fd_pr__nfet_01v8` ($L = 0.15\,\mu\text{m}$, $W_n = 0.50\,\mu\text{m}$) cho các nhánh logic chuẩn (tỉ lệ $W_p / W_n = 2:1$ giúp cân bằng sườn lên/xuống).
* **Cấu trúc hàng chuẩn để ghép sát (*Horizontal Abutment*):**
  * Tất cả leaf cell có **cùng chiều cao cell** (khoảng cách tâm-tâm giữa thanh `VPWR` và `VGND`), cùng vị trí dải `nwell` phía trên và vùng `psub` phía dưới.
  * Thanh nguồn `VPWR` ($1.8\text{ V}$) và đất `VGND` ($0\text{ V}$) chạy ngang liên tục trên lớp `met1` dọc mép trên/dưới cell, tích hợp sẵn tiếp xúc nền/giếng (`n+ tap` nối `VPWR` trong `nwell`, `p+ tap` nối `VGND` ở nền p) trong mỗi cell để không bao giờ vi phạm luật khoảng cách latch-up của `sky130A` khi ghép mảng.
  * Đi dây nội bộ cell ưu tiên `poly`, `li1` và `met1`; đi dây liên kết ngang/dọc cấp macro ưu tiên `met1` và `met2`.

### 6.2. Phân cấp Thư viện Cell & Macro Full-Custom
| Cấp độ | Tên khối | Cấu trúc mạch CMOS tĩnh | Các chân giao tiếp |
| :--- | :--- | :--- | :--- |
| **Leaf 1** | `cmos_inv` | Inverter CMOS tĩnh chuẩn (1 PMOS + 1 NMOS = 2 MOSFET). | `A`, `Y`, `VPWR`, `VGND` |
| **Leaf 2** | `cmos_mux2` | MUX 2:1 tĩnh dùng 2 nhánh tristate CMOS + `inv(S)` + `inv` đệm ngõ ra (hoặc đảo ngõ vào, tổng 10–12 MOSFET), đảm bảo mức logic đầy đủ $0\text{–}1.8\text{ V}$ không sụt áp $V_{th}$. | `D0`, `D1`, `S`, `Y`, `VPWR`, `VGND` |
| **Leaf 3** | `cmos_dffr` | D-Flip-Flop Master-Slave tĩnh kích cạnh lên `CLK`, reset bất đồng bộ mức thấp `RST_N` (dùng cổng `NAND2` + nhánh hồi tiếp tristate tĩnh + bộ tạo pha xung nhịp `CLK`/`CLKB` nội bộ, 22–26 MOSFET). | `CLK`, `RST_N`, `D`, `Q`, `VPWR`, `VGND` |
| **Mid** | `bitslice_1bit` | Ghép sát ngang `cmos_mux2` + `cmos_dffr` (`mux.Y` nối sang `dff.D`). | `clk`, `rst_n`, `sel_i`, `in0_i`, `in1_i`, `q_o`, `VPWR`, `VGND` |
| **Macro 1** | `piso_core_4bit` | Ghép hàng ngang 4 khối `bitslice_1bit`, nối chuỗi dịch phải LSB-first (`slice[3].in0_i` nối `VGND`). | `clk`, `rst_n`, `load_i`, `p_data_i[3:0]`, `s_data_o`, `VPWR`, `VGND` |
| **Macro 2** | `sipo_core_4bit` | Ghép hàng ngang 4 khối `bitslice_1bit`, nối chuỗi dịch phải + vòng hồi tiếp giữ `q[i]` khi `shift_en_i=0`. | `clk`, `rst_n`, `shift_en_i`, `s_data_i`, `p_data_o[3:0]`, `VPWR`, `VGND` |
| **Macro 3** | `loopback_core_4bit` | Ghép `piso_core_4bit` và `sipo_core_4bit` (2 hàng hoặc 1 dải 8 `bitslice_1bit`), nối `s_data_o` sang `s_data_i`. | `clk`, `rst_n`, `load_i`, `shift_en_i`, `p_data_i[3:0]`, `s_data_o`, `p_data_o[3:0]`, `VPWR`, `VGND` |

### 6.3. Quy trình Kiểm chứng Vật lý Full-Custom
Mỗi một cell/macro từ `cmos_inv` đến `loopback_core_4bit` đều phải vượt qua đủ 4 cổng kiểm tra trước khi ghép lên cấp cao hơn:
1. **Schematic (`Xschem`):** Sơ đồ nguyên lý sạch chân kết nối, xuất netlist `.spice` chuẩn cho LVS và mô phỏng Pre-layout.
2. **Layout & DRC (`Magic`):** Báo cáo `drc count` = **`0` lỗi** trên techfile `sky130A.tech`; xuất `.gds`, `.lvs.spice` (`ext2spice lvs`) và `.pex.spice` (`ext2spice cthresh 0 rthresh 0`).
3. **LVS (`Netgen`):** Chạy `netgen -batch lvs` với `sky130A_setup.tcl` đối chiếu giữa netlist `Xschem` và netlist trích xuất từ `Magic`, đạt kết quả **`Circuits match uniquely`**.
4. **SPICE Simulation (`ngspice`):** Chạy cả Pre-layout và Post-layout (`.pex.spice`) kiểm chứng chức năng logic, sườn xung, thời gian thiết lập/trễ truyền và dòng tiêu thụ.

---

## 7. Hạ tầng Thực thi VMware Linux, Đối chiếu PPA & Tổ chức Dự án

### 7.1. Mô hình kết nối Windows $\leftrightarrow$ Linux VMware (`IIC-OSIC-TOOLS`)
* **Trên Windows (`e:\Project\vlsi-1`):** Nơi lưu mã nguồn, quản lý Git và soạn thảo tài liệu. Thư mục này được chia sẻ vào máy ảo qua **VMware Shared Folder** (mặc định `/mnt/hgfs/vlsi-1`).
* **Trên Linux VM (`~/vlsi_work/vlsi-1`):** Do `sky130A` chứa nhiều symlink POSIX và công cụ EDA tạo nhiều file tạm, mọi lệnh build/PnR/extract được gọi từ Windows qua **SSH** sẽ đồng bộ mã nguồn từ `/mnt/hgfs/vlsi-1` sang `~/vlsi_work/vlsi-1` (trên phân vùng `ext4` nội bộ của Linux), chạy bên trong container Docker **`hpretl/iic-osic-tools`**, rồi chép các file kết quả gọn nhẹ (`.gds`, `.mag`, `.sch`, `.spice`, `.rpt`, `.csv`, hình chụp layout/waveform) về lại repo.
* Cấu hình kết nối được tập trung tại `sim/env.mk` (`VM_SSH_HOST`, `VM_SHARE_DIR`, `VM_WORK_DIR`, `DOCKER_IMAGE`) để dễ dàng thay đổi IP/user máy ảo mà không phải sửa từng script.

### 7.2. Bộ chỉ tiêu đối chiếu PPA chuẩn hóa (`loopback_core_4bit`: Full-Custom vs. Semi-Custom)
Cả 2 netlist hậu layout có ký sinh RC (`asic/full_custom/.../loopback_core_4bit.pex.spice` và `asic/semi_custom/.../loopback_core_4bit.pex.spice`) được đặt vào **cùng một testbench `ngspice` chuẩn hóa**:
* **Điều kiện đo:** Góc công nghệ `tt`, nhiệt độ $25^\circ\text{C}$, $V_{DD} = 1.8\text{ V}$, sườn xung kích thích $t_r = t_f = 100\text{ ps}$, tụ tải gắn tại mọi ngõ ra $C_{\text{load}} = 10\text{ fF}$, kịch bản truyền nối tiếp chuỗi mẫu chuẩn (`4'hB` $\rightarrow$ `4'h5` $\rightarrow$ `4'hF` $\rightarrow$ `4'h0`).
* **Các đại lượng trích xuất tự động ra bảng CSV/Markdown:**
  1. **Area ($\mu\text{m}^2$) & Transistor Count:** Diện tích hộp bao (*bounding box* core layout trong `Magic`), mật độ transistor và số lượng MOSFET thực tế.
  2. **Timing & Max Frequency:** Độ trễ truyền $t_{\text{clk}\to Q}$ (tại mức $50\%\,V_{DD} = 0.9\text{ V}$) của `s_data_o` & `p_data_o[3:0]`, thời gian tăng/giảm $t_r / t_f$ ($10\%\text{–}90\%$), và tần số hoạt động cực đại $f_{\max}$ (quét chu kỳ clock nhỏ nhất mà chuỗi nhận vẫn khớp 100%).
  3. **Power & Energy:** Công suất động trung bình $P_{\text{dyn}}$ ($\mu\text{W}$) tại $100\text{ MHz}$, công suất rò tĩnh $P_{\text{leak}}$ ($\text{nW}$) khi giữ clock đứng yên, và tích công suất-trễ **PDP** ($\text{fJ}$).

### 7.3. Cấu trúc thư mục dự án
```text
vlsi-1/
├── rtl/
│   ├── bitslice_1bit.v
│   ├── piso_core_4bit.v
│   ├── sipo_core_4bit.v
│   ├── loopback_core_4bit.v
│   ├── piso_4bit.v
│   ├── sipo_4bit.v
│   └── converter_top.v
├── tb/
│   ├── common/
│   │   └── converter_checker.sv
│   └── sv/
│       ├── tb_core_sv.sv
│       └── tb_converter_sv.sv
├── asic/
│   ├── semi_custom/
│   │   ├── loopback_core_4bit/
│   │   │   └── config.json
│   │   ├── converter_top/
│   │   │   └── config.json
│   │   └── scripts/
│   │       ├── run_librelane.sh
│   │       └── extract_and_lvs.sh
│   └── full_custom/
│       ├── xschem/          # .sch & .sym cho cmos_inv, cmos_mux2, cmos_dffr, bitslice_1bit, *_core_4bit
│       ├── magic/           # .mag & script Tcl sinh/kiểm tra layout, DRC, GDS, RC extraction
│       ├── lvs/             # Script chạy Netgen LVS & báo cáo đối chiếu từng cell/macro
│       └── spice/           # Testbench ngspice Pre-layout & Post-layout từng cấp
├── benchmark/
│   ├── tb_ppa_compare.spice # Testbench ngspice chuẩn hóa đo đối đầu Full-Custom vs Semi-Custom
│   ├── parse_ppa.py         # Script trích xuất số liệu PPA sang CSV & bảng Markdown
│   └── results/             # Bảng tổng hợp PPA, log DRC/LVS, ảnh chụp layout & dạng sóng
├── sim/
│   ├── env.mk               # Cấu hình SSH VM, đường dẫn /mnt/hgfs, ~/vlsi_work, Docker image
│   ├── setup_vm.sh          # Script tự động cài Docker, kéo IIC-OSIC-TOOLS & kiểm tra sky130A trên VM
│   └── Makefile             # Điểm vào điều phối lint, sim_rtl, semi_custom, full_custom, ppa_report
└── docs/
    ├── superpowers/
    │   ├── specs/
    │   │   └── 2026-12-03-4bit-piso-sipo-design.md
    │   └── plans/           # 4 file Implementation Plan theo giai đoạn
    └── README.md
```

### 7.4. Lộ trình 4 Bản Kế hoạch Triển khai (Implementation Plans)
1. **Plan 1 (`2026-12-03-plan-1-env-and-rtl.md`):** Thiết lập kết nối SSH + VMware Shared Folder + Docker `IIC-OSIC-TOOLS` trên máy ảo Linux; hiện thực toàn bộ `rtl/*.v` và kiểm chứng sạch bằng `Verilator` + `Icarus Verilog` + `GTKWave`.
2. **Plan 2 (`2026-12-03-plan-2-semi-custom-sky130.md`):** Chạy luồng Semi-Custom RTL-to-GDSII (`LibreLane`/`OpenROAD` + `Magic` DRC/PEX + `Netgen` LVS + `OpenSTA` + `ngspice`) cho cả `loopback_core_4bit` và `converter_top`.
3. **Plan 3 (`2026-12-03-plan-3-full-custom-sky130.md`):** Thiết kế Full-Custom từ mức MOSFET (`cmos_inv`, `cmos_mux2`, `cmos_dffr` $\rightarrow$ `bitslice_1bit` $\rightarrow$ `piso_core_4bit`, `sipo_core_4bit`, `loopback_core_4bit`) trên `Xschem` + `Magic`, đạt 100% DRC/LVS clean và chạy `ngspice` Pre/Post-layout.
4. **Plan 4 (`2026-12-03-plan-4-ppa-benchmark-and-docs.md`):** Chạy đo đạc đối chiếu PPA chuẩn hóa trên `ngspice` giữa Full-Custom và Semi-Custom, xuất biểu đồ/dạng sóng/ảnh layout và hoàn thiện báo cáo kỹ thuật `docs/README.md`.

---

## 8. Tiêu chí Nghiệm thu Tổng thể (Acceptance Criteria)
1. **Digital RTL:** `0` cảnh báo `verilator --lint-only -Wall`; vượt qua 100% bài kiểm tra trên `tb_core_sv` và 5 test suites trên `tb_converter_sv` (cho cả `LSB_FIRST = 1` và `0`) với `0` lỗi giao thức.
2. **Semi-Custom (`sky130_fd_sc_hd`):** Cả `loopback_core_4bit` và `converter_top` xuất ra GDSII hoàn chỉnh, đạt `Setup/Hold WNS >= 0` ở $100\text{ MHz}$, `Magic DRC = 0`, `Netgen LVS = Match`, và `loopback_core_4bit` chạy đúng dạng sóng trên `ngspice` hậu layout.
3. **Full-Custom (`sky130_fd_pr`):** Toàn bộ 7 khối phân cấp (`cmos_inv`, `cmos_mux2`, `cmos_dffr`, `bitslice_1bit`, `piso_core_4bit`, `sipo_core_4bit`, `loopback_core_4bit`) đều đạt `Magic DRC = 0`, `Netgen LVS = Circuits match uniquely`, xuất GDSII hợp lệ và mô phỏng đúng trên `ngspice` cả trước lẫn sau khi trích xuất RC ký sinh.
4. **Đối chiếu PPA:** Có bảng số liệu định lượng đầy đủ và nhất quán về Diện tích ($\mu\text{m}^2$), Số lượng transistor, Độ trễ $t_{\text{clk}\to Q}$, $f_{\max}$, Công suất động $P_{\text{dyn}}$, Công suất rò $P_{\text{leak}}$ và PDP giữa Full-Custom và Semi-Custom dưới cùng một điều kiện biên vật lý.
