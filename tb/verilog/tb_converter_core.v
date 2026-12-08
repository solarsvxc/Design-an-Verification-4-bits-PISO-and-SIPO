`timescale 1ns / 1ps

//------------------------------------------------------------------------------
// Testbench: tb_converter_core
// Standard : Strict IEEE 1364-2001 (Verilog-2001) for Icarus Verilog (-g2001)
// Purpose  : Self-checking verification of converter_top (fixed LSB-first):
//              Suite 1: Directed 4'b1101 + cycle-by-cycle alignment table +
//                       asymmetric 4'b1011 LSB-first bit-order verification
//              Suite 2: Exhaustive 4'h0..4'hF single-word loopback
//              Suite 3: 0-bubble back-to-back 16-word streaming (tx_load_i=1
//                       held across tx_ready_o=0)
//              Suite 4: Safe loopback_en_i 1->0 switch + independent full-duplex
//                       P2S/S2P operation with 1..3-cycle rx_serial_valid_i gaps
//              Suite 5: Mid-frame async reset right after 3rd bit + clean
//                       4'b1101 recovery without frame slip
//------------------------------------------------------------------------------
module tb_converter_core;

    localparam DATA_WIDTH = 4;
    localparam CLK_HALF   = 5; // 10 ns clock period (100 MHz)

    reg                   clk;
    reg                   rst_n;
    reg                   loopback_en_i;
    reg                   tx_load_i;
    reg  [DATA_WIDTH-1:0] tx_p_data_i;
    reg                   rx_serial_valid_i;
    reg                   rx_serial_i;

    wire                  tx_ready_o;
    wire                  tx_serial_valid_o;
    wire                  tx_serial_o;
    wire                  tx_done_o;
    wire                  rx_data_ready_o;
    wire [DATA_WIDTH-1:0] rx_p_data_o;

    integer total_checks;
    integer pass_count;
    integer fail_count;

    // Continuous invariant monitor state
    reg                  mon_ready_prev;
    reg [DATA_WIDTH-1:0] mon_pdata_prev;
    reg                  mon_valid_after_rst;

    // Suite loop & capture state
    reg [DATA_WIDTH-1:0] b2b_vec [0:15];
    reg [DATA_WIDTH-1:0] rx_q    [0:15];
    integer              rx_cnt;
    integer              s3_active;
    integer              s4_tx_bits;
    reg [DATA_WIDTH-1:0] s4_tx_cap;
    integer              s4_active;

    integer i;
    integer cyc;

    //--------------------------------------------------------------------------
    // DUT Instantiation: converter_top (4-bit, Fixed LSB-first)
    //--------------------------------------------------------------------------
    converter_top #(
        .DATA_WIDTH (DATA_WIDTH)
    ) u_dut (
        .clk               (clk),
        .rst_n             (rst_n),
        .loopback_en_i     (loopback_en_i),
        .tx_load_i         (tx_load_i),
        .tx_p_data_i       (tx_p_data_i),
        .tx_ready_o        (tx_ready_o),
        .tx_serial_valid_o (tx_serial_valid_o),
        .tx_serial_o       (tx_serial_o),
        .tx_done_o         (tx_done_o),
        .rx_serial_valid_i (rx_serial_valid_i),
        .rx_serial_i       (rx_serial_i),
        .rx_data_ready_o   (rx_data_ready_o),
        .rx_p_data_o       (rx_p_data_o)
    );

    //--------------------------------------------------------------------------
    // 100 MHz System Clock Generation (T = 10 ns)
    //--------------------------------------------------------------------------
    initial begin
        clk = 1'b0;
        forever #(CLK_HALF) clk = ~clk;
    end

    //--------------------------------------------------------------------------
    // Watchdog Timer
    //--------------------------------------------------------------------------
    initial begin
        #100000;
        $display("[FATAL] Watchdog timeout at t=%0t ns!", $time);
        fail_count = fail_count + 1;
        $finish(1);
    end

    //--------------------------------------------------------------------------
    // Self-Checking Assertion Helpers (Pure Verilog-2001)
    //--------------------------------------------------------------------------
    task check_bit;
        input actual;
        input expected;
        input [8*56-1:0] tag;
        begin
            total_checks = total_checks + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] t=%0t ns | %0s | expected=%b got=%b",
                         $time, tag, expected, actual);
            end
        end
    endtask

    task check_word;
        input [DATA_WIDTH-1:0] actual;
        input [DATA_WIDTH-1:0] expected;
        input [8*56-1:0]       tag;
        begin
            total_checks = total_checks + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] t=%0t ns | %0s | expected=4'b%b (0x%h) got=4'b%b (0x%h)",
                         $time, tag, expected, expected, actual, actual);
            end
        end
    endtask

    task check_int;
        input integer actual;
        input integer expected;
        input [8*56-1:0] tag;
        begin
            total_checks = total_checks + 1;
            if (actual == expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] t=%0t ns | %0s | expected=%0d got=%0d",
                         $time, tag, expected, actual);
            end
        end
    endtask

    //--------------------------------------------------------------------------
    // Continuous Protocol Invariant Monitor (sampled at negedge clk mid-cycle)
    //--------------------------------------------------------------------------
    always @(negedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mon_ready_prev      <= 1'b0;
            mon_pdata_prev      <= {DATA_WIDTH{1'b0}};
            mon_valid_after_rst <= 1'b0;
        end else begin
            if ((^tx_ready_o === 1'bx) || (^tx_serial_valid_o === 1'bx) ||
                (^tx_done_o  === 1'bx) || (^rx_data_ready_o   === 1'bx)) begin
                total_checks = total_checks + 1;
                fail_count   = fail_count + 1;
                $display("[FAIL] t=%0t ns | Control X/Z detected", $time);
            end else begin
                total_checks = total_checks + 1;
                pass_count   = pass_count + 1;
            end

            if (tx_done_o && !(tx_serial_valid_o && tx_ready_o)) begin
                total_checks = total_checks + 1;
                fail_count   = fail_count + 1;
                $display("[FAIL] t=%0t ns | tx_done_o without valid & ready", $time);
            end

            if (mon_ready_prev && rx_data_ready_o) begin
                total_checks = total_checks + 1;
                fail_count   = fail_count + 1;
                $display("[FAIL] t=%0t ns | rx_data_ready_o wide >1 cycle", $time);
            end

            if (mon_valid_after_rst && !rx_data_ready_o) begin
                check_word(rx_p_data_o, mon_pdata_prev, "INV: rx_p_data_o hold stability");
            end

            mon_ready_prev      <= rx_data_ready_o;
            mon_pdata_prev      <= rx_p_data_o;
            mon_valid_after_rst <= 1'b1;

            if (s3_active != 0) begin
                if (rx_data_ready_o) begin
                    rx_q[rx_cnt] = rx_p_data_o;
                    rx_cnt = rx_cnt + 1;
                end
            end

            if (s4_active != 0) begin
                if (tx_serial_valid_o) begin
                    s4_tx_cap[s4_tx_bits] = tx_serial_o;
                    s4_tx_bits = s4_tx_bits + 1;
                end
            end
        end
    end

    //--------------------------------------------------------------------------
    // Single-Word Loopback Helper Task (checks latency = 5 cycles after load)
    //--------------------------------------------------------------------------
    task run_single_loopback_word;
        input [DATA_WIDTH-1:0] word_in;
        input                  print_table;
        integer step;
        begin
            @(posedge clk);
            #1;
            tx_load_i   = 1'b1;
            tx_p_data_i = word_in;

            if (print_table) begin
                $display("--------------------------------------------------------------------------------------");
                $display(" Cycle | load | ready | s_valid | s_out(LSB) | done | s2p_cnt | data_ready | rx_p_data");
                $display("--------------------------------------------------------------------------------------");
            end

            // Cycle 1: Parallel load asserted before Posedge 1
            @(negedge clk);
            if (print_table) begin
                $display("   1   |  %b   |   %b   |    %b    |     %b      |  %b   |    %0d    |     %b      |   %b",
                         tx_load_i, tx_ready_o, tx_serial_valid_o, tx_serial_o,
                         tx_done_o, u_dut.u_s2p.bit_cnt_q, rx_data_ready_o, rx_p_data_o);
            end
            check_bit(tx_ready_o, 1'b1, "Cycle1: tx_ready_o high before load");

            @(posedge clk);
            #1;
            tx_load_i   = 1'b0;
            tx_p_data_i = {DATA_WIDTH{1'b0}};

            // Cycles 2..5: 4 valid serial bits shift LSB-first (b0, b1, b2, b3)
            for (step = 0; step < DATA_WIDTH; step = step + 1) begin
                @(negedge clk);
                if (print_table) begin
                    $display("   %0d   |  %b   |   %b   |    %b    |     %b      |  %b   |    %0d    |     %b      |   %b",
                             step + 2, tx_load_i, tx_ready_o, tx_serial_valid_o, tx_serial_o,
                             tx_done_o, u_dut.u_s2p.bit_cnt_q, rx_data_ready_o, rx_p_data_o);
                end

                check_bit(tx_serial_valid_o, 1'b1,          "Shift: tx_serial_valid_o == 1");
                check_bit(tx_serial_o,       word_in[step], "Shift: LSB-first serial bit order");
                check_bit(rx_data_ready_o,   1'b0,          "Shift: rx_data_ready_o low while shifting");

                if (step < DATA_WIDTH - 1) begin
                    check_bit(tx_ready_o, 1'b0, "Shift[0..2]: tx_ready_o == 0");
                    check_bit(tx_done_o,  1'b0, "Shift[0..2]: tx_done_o == 0");
                end else begin
                    check_bit(tx_ready_o, 1'b1, "Shift[3]: tx_ready_o == 1 on last bit");
                    check_bit(tx_done_o,  1'b1, "Shift[3]: tx_done_o == 1 on last bit");
                end
            end

            // Cycle 6 (5th cycle after Posedge 1): S2P latches full word & pulses data_ready_o
            @(negedge clk);
            if (print_table) begin
                $display("   6   |  %b   |   %b   |    %b    |     %b      |  %b   |    %0d    |     %b      |   %b",
                         tx_load_i, tx_ready_o, tx_serial_valid_o, tx_serial_o,
                         tx_done_o, u_dut.u_s2p.bit_cnt_q, rx_data_ready_o, rx_p_data_o);
            end
            check_bit(tx_serial_valid_o, 1'b0, "Cycle6: tx_serial_valid_o returns 0");
            check_bit(tx_serial_o,       1'b0, "Cycle6: tx_serial_o cleared to 0");
            check_bit(rx_data_ready_o,   1'b1, "Cycle6: rx_data_ready_o 1-cycle pulse");
            check_word(rx_p_data_o, word_in,   "Cycle6: recovered parallel word");

            // Cycle 7: rx_data_ready_o drops to 0 and rx_p_data_o holds word_in
            @(negedge clk);
            if (print_table) begin
                $display("   7   |  %b   |   %b   |    %b    |     %b      |  %b   |    %0d    |     %b      |   %b",
                         tx_load_i, tx_ready_o, tx_serial_valid_o, tx_serial_o,
                         tx_done_o, u_dut.u_s2p.bit_cnt_q, rx_data_ready_o, rx_p_data_o);
                $display("--------------------------------------------------------------------------------------");
            end
            check_bit(rx_data_ready_o, 1'b0, "Cycle7: rx_data_ready_o deasserts after 1 cycle");
            check_word(rx_p_data_o, word_in, "Cycle7: rx_p_data_o held stable");
        end
    endtask

    //--------------------------------------------------------------------------
    // Helper Task: Drive 1 S2P frame on external RX pins with programmable gaps
    //--------------------------------------------------------------------------
    task drive_s2p_gapped_word;
        input [DATA_WIDTH-1:0] word_in;
        input integer          gap0;
        input integer          gap1;
        input integer          gap2;
        input integer          post_idle;
        integer bit_idx;
        integer g;
        integer cur_gap;
        begin
            for (bit_idx = 0; bit_idx < DATA_WIDTH; bit_idx = bit_idx + 1) begin
                cur_gap = (bit_idx == 0) ? 0 :
                          (bit_idx == 1) ? gap0 :
                          (bit_idx == 2) ? gap1 : gap2;

                for (g = 0; g < cur_gap; g = g + 1) begin
                    @(posedge clk);
                    #1;
                    rx_serial_valid_i = 1'b0;
                    rx_serial_i       = ~word_in[bit_idx];
                    @(negedge clk);
                    check_bit(rx_data_ready_o, 1'b0, "Suite4 gap: rx_data_ready_o stays 0");
                end

                @(posedge clk);
                #1;
                rx_serial_valid_i = 1'b1;
                rx_serial_i       = word_in[bit_idx];
            end

            @(posedge clk);
            #1;
            rx_serial_valid_i = 1'b0;
            rx_serial_i       = 1'b0;

            @(negedge clk);
            check_bit(rx_data_ready_o, 1'b1, "Suite4: rx_data_ready_o pulses 1 cycle");
            check_word(rx_p_data_o, word_in, "Suite4: gapped S2P recovered word");

            for (g = 0; g < post_idle; g = g + 1) begin
                @(negedge clk);
                check_bit(rx_data_ready_o, 1'b0, "Suite4 post-frame: rx_data_ready_o stays 0");
                check_word(rx_p_data_o, word_in, "Suite4 post-frame: rx_p_data_o held");
            end
        end
    endtask

    //--------------------------------------------------------------------------
    // Main Verification Stimulus & 5 Test Suites
    //--------------------------------------------------------------------------
    initial begin
        $dumpfile("sim/icarus/converter_core.vcd");
        $dumpvars(0, tb_converter_core);

        total_checks      = 0;
        pass_count        = 0;
        fail_count        = 0;
        s3_active         = 0;
        s4_active         = 0;
        rx_cnt            = 0;

        rst_n             = 1'b0;
        loopback_en_i     = 1'b1;
        tx_load_i         = 1'b0;
        tx_p_data_i       = 4'b0000;
        rx_serial_valid_i = 1'b0;
        rx_serial_i       = 1'b0;

        #(CLK_HALF * 3);
        check_bit(tx_ready_o,        1'b1,    "Reset: tx_ready_o == 1");
        check_bit(tx_serial_valid_o, 1'b0,    "Reset: tx_serial_valid_o == 0");
        check_bit(tx_serial_o,       1'b0,    "Reset: tx_serial_o == 0");
        check_bit(tx_done_o,         1'b0,    "Reset: tx_done_o == 0");
        check_bit(rx_data_ready_o,   1'b0,    "Reset: rx_data_ready_o == 0");
        check_word(rx_p_data_o,      4'b0000, "Reset: rx_p_data_o == 0");

        @(posedge clk);
        #1;
        rst_n = 1'b1;

        //======================================================================
        // SUITE 1: Directed Reference Word 4'b1101 + Asymmetric 4'b1011
        //======================================================================
        $display("\n=== [SUITE 1] Directed Reference Test (LSB-first): 4'b1101 & 4'b1011 ===");
        run_single_loopback_word(4'b1101, 1'b1);
        run_single_loopback_word(4'b1011, 1'b0);

        //======================================================================
        // SUITE 2: Exhaustive Loopback Sweep 4'h0 .. 4'hF
        //======================================================================
        $display("\n=== [SUITE 2] Exhaustive Loopback Sweep: 4'h0 .. 4'hF ===");
        for (i = 0; i < 16; i = i + 1) begin
            run_single_loopback_word(i[DATA_WIDTH-1:0], 1'b0);
        end

        //======================================================================
        // SUITE 3: 0-Bubble Back-to-Back 16-Word Stream
        //======================================================================
        $display("\n=== [SUITE 3] 0-Bubble Back-to-Back 16-Word Streaming ===");
        b2b_vec[0]  = 4'b1101;
        b2b_vec[1]  = 4'b0110;
        b2b_vec[2]  = 4'b1010;
        b2b_vec[3]  = 4'b0101;
        b2b_vec[4]  = 4'b1111;
        b2b_vec[5]  = 4'b0000;
        b2b_vec[6]  = 4'b1011;
        b2b_vec[7]  = 4'b0001;
        b2b_vec[8]  = 4'b1000;
        b2b_vec[9]  = 4'b0011;
        b2b_vec[10] = 4'b1100;
        b2b_vec[11] = 4'b0111;
        b2b_vec[12] = 4'b1110;
        b2b_vec[13] = 4'b0010;
        b2b_vec[14] = 4'b0100;
        b2b_vec[15] = 4'b1001;

        rx_cnt    = 0;
        s3_active = 1;

        @(posedge clk);
        #1;
        tx_load_i   = 1'b1;
        tx_p_data_i = b2b_vec[0];

        for (i = 0; i < 16; i = i + 1) begin
            tx_p_data_i = b2b_vec[i];
            @(posedge clk);
            while (tx_ready_o !== 1'b1) begin
                @(posedge clk);
            end
            #1;
            if (i < 15) begin
                tx_load_i   = 1'b1;
                tx_p_data_i = b2b_vec[i + 1];
            end else begin
                tx_load_i   = 1'b0;
                tx_p_data_i = 4'b0000;
            end
        end

        for (cyc = 0; cyc < DATA_WIDTH; cyc = cyc + 1) begin
            @(negedge clk);
            check_bit(tx_serial_valid_o, 1'b1, "Suite3 tail: tx_serial_valid_o == 1");
        end
        @(negedge clk);
        check_bit(tx_serial_valid_o, 1'b0, "Suite3 end: P2S idle after 64 serial cycles");

        s3_active = 0;
        check_int(rx_cnt, 16, "Suite3: received all 16 back-to-back words");
        for (i = 0; i < 16; i = i + 1) begin
            check_word(rx_q[i], b2b_vec[i], "Suite3: back-to-back word match");
        end

        //======================================================================
        // SUITE 4: Safe Mode Switch (loopback_en_i 1->0) + Full-Duplex Bit-Gap
        //======================================================================
        $display("\n=== [SUITE 4] Safe Mode Switch & Independent Full-Duplex Bit-Gap ===");
        @(posedge clk);
        while ((tx_serial_valid_o !== 1'b0) || (rx_data_ready_o !== 1'b0)) begin
            @(posedge clk);
        end
        #1;
        loopback_en_i = 1'b0;

        s4_tx_bits = 0;
        s4_tx_cap  = 4'b0000;
        s4_active  = 1;

        fork
            begin : s4_p2s_branch
                @(posedge clk);
                #1;
                tx_load_i   = 1'b1;
                tx_p_data_i = 4'b1010;
                @(posedge clk);
                #1;
                tx_load_i   = 1'b0;
                tx_p_data_i = 4'b0000;
                repeat (5) @(posedge clk);
            end
            begin : s4_s2p_branch
                drive_s2p_gapped_word(4'b1101, 1, 2, 3, 3);
                drive_s2p_gapped_word(4'b1001, 3, 1, 2, 2);
            end
        join

        s4_active = 0;
        check_int(s4_tx_bits, 4, "Suite4: P2S emitted 4 independent serial bits");
        check_word(s4_tx_cap, 4'b1010, "Suite4: P2S independent serial payload");

        @(posedge clk);
        while ((tx_serial_valid_o !== 1'b0) || (rx_data_ready_o !== 1'b0)) begin
            @(posedge clk);
        end
        #1;
        loopback_en_i = 1'b1;

        //======================================================================
        // SUITE 5: Mid-Frame Async Reset After 3rd Bit & 4'b1101 Recovery
        //======================================================================
        $display("\n=== [SUITE 5] Mid-Frame Async Reset After 3rd Bit & Recovery ===");
        @(posedge clk);
        #1;
        tx_load_i   = 1'b1;
        tx_p_data_i = 4'b0110;
        @(posedge clk);
        #1;
        tx_load_i   = 1'b0;
        tx_p_data_i = 4'b0000;

        @(posedge clk);
        @(posedge clk);
        @(posedge clk);
        #1;
        check_int(u_dut.u_s2p.bit_cnt_q, 3, "Suite5 pre-reset: s2p bit_cnt_q == 3");

        #1;
        rst_n = 1'b0;
        #1;
        check_int(u_dut.u_s2p.bit_cnt_q, 0, "Suite5 async-rst: s2p bit_cnt_q cleared to 0");
        check_bit(rx_data_ready_o,   1'b0, "Suite5 async-rst: no spurious rx_data_ready_o");
        check_bit(tx_serial_valid_o, 1'b0, "Suite5 async-rst: tx_serial_valid_o == 0");
        check_bit(tx_ready_o,        1'b1, "Suite5 async-rst: tx_ready_o == 1");

        repeat (2) begin
            @(negedge clk);
            check_bit(rx_data_ready_o, 1'b0, "Suite5 rst-hold: rx_data_ready_o == 0");
        end

        @(posedge clk);
        #1;
        rst_n = 1'b1;
        run_single_loopback_word(4'b1101, 1'b1);

        //======================================================================
        // Final Summary Report
        //======================================================================
        $display("\n====================================================================");
        $display(" CORE VERIFICATION SUMMARY: TOTAL CHECKS = %0d | PASS = %0d | FAIL = %0d",
                 total_checks, pass_count, fail_count);
        if (fail_count == 0) begin
            $display(" RESULT: PASS (All 5 Suites Verified — Fixed LSB-First)");
            $display("====================================================================\n");
            $finish;
        end else begin
            $display(" RESULT: FAIL (%0d checks failed)", fail_count);
            $display("====================================================================\n");
            $finish(1);
        end
    end

endmodule
