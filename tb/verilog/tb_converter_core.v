`timescale 1ns / 1ps

//------------------------------------------------------------------------------
// Testbench: tb_converter_core
// Standard : Strict IEEE 1364-2001 (Verilog-2001) for Icarus Verilog (-g2001)
// Purpose  : Self-checking verification of converter_top across both
//            LSB_FIRST=1 (UART-style) and LSB_FIRST=0 (SPI-style) instances:
//              Suite 1: Directed 4'b1101 + cycle-by-cycle alignment table +
//                       asymmetric 4'b1011 bit-order check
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

    reg                   lsb_rx_serial_valid_i;
    reg                   lsb_rx_serial_i;
    reg                   msb_rx_serial_valid_i;
    reg                   msb_rx_serial_i;

    wire                  lsb_tx_ready_o;
    wire                  lsb_tx_serial_valid_o;
    wire                  lsb_tx_serial_o;
    wire                  lsb_tx_done_o;
    wire                  lsb_rx_data_ready_o;
    wire [DATA_WIDTH-1:0] lsb_rx_p_data_o;

    wire                  msb_tx_ready_o;
    wire                  msb_tx_serial_valid_o;
    wire                  msb_tx_serial_o;
    wire                  msb_tx_done_o;
    wire                  msb_rx_data_ready_o;
    wire [DATA_WIDTH-1:0] msb_rx_p_data_o;

    integer total_checks;
    integer pass_count;
    integer fail_count;

    // Continuous invariant monitor state
    reg                  mon_ready_prev_lsb;
    reg                  mon_ready_prev_msb;
    reg [DATA_WIDTH-1:0] mon_pdata_prev_lsb;
    reg [DATA_WIDTH-1:0] mon_pdata_prev_msb;
    reg                  mon_valid_after_rst;

    // Suite loop & helper variables
    reg [DATA_WIDTH-1:0] b2b_vec  [0:15];
    reg [DATA_WIDTH-1:0] rx_q_lsb [0:15];
    reg [DATA_WIDTH-1:0] rx_q_msb [0:15];
    integer              rx_cnt_lsb;
    integer              rx_cnt_msb;
    integer              s3_active;
    integer              s4_tx_bits_lsb;
    integer              s4_tx_bits_msb;
    reg [DATA_WIDTH-1:0] s4_tx_cap_lsb;
    reg [DATA_WIDTH-1:0] s4_tx_cap_msb;
    integer              s4_active;

    integer i;
    integer cyc;

    //--------------------------------------------------------------------------
    // Dual DUT Instantiations: LSB_FIRST = 1 (UART) & LSB_FIRST = 0 (SPI)
    //--------------------------------------------------------------------------
    converter_top #(
        .DATA_WIDTH (DATA_WIDTH),
        .LSB_FIRST  (1)
    ) u_dut_lsb (
        .clk               (clk),
        .rst_n             (rst_n),
        .loopback_en_i     (loopback_en_i),
        .tx_load_i         (tx_load_i),
        .tx_p_data_i       (tx_p_data_i),
        .tx_ready_o        (lsb_tx_ready_o),
        .tx_serial_valid_o (lsb_tx_serial_valid_o),
        .tx_serial_o       (lsb_tx_serial_o),
        .tx_done_o         (lsb_tx_done_o),
        .rx_serial_valid_i (lsb_rx_serial_valid_i),
        .rx_serial_i       (lsb_rx_serial_i),
        .rx_data_ready_o   (lsb_rx_data_ready_o),
        .rx_p_data_o       (lsb_rx_p_data_o)
    );

    converter_top #(
        .DATA_WIDTH (DATA_WIDTH),
        .LSB_FIRST  (0)
    ) u_dut_msb (
        .clk               (clk),
        .rst_n             (rst_n),
        .loopback_en_i     (loopback_en_i),
        .tx_load_i         (tx_load_i),
        .tx_p_data_i       (tx_p_data_i),
        .tx_ready_o        (msb_tx_ready_o),
        .tx_serial_valid_o (msb_tx_serial_valid_o),
        .tx_serial_o       (msb_tx_serial_o),
        .tx_done_o         (msb_tx_done_o),
        .rx_serial_valid_i (msb_rx_serial_valid_i),
        .rx_serial_i       (msb_rx_serial_i),
        .rx_data_ready_o   (msb_rx_data_ready_o),
        .rx_p_data_o       (msb_rx_p_data_o)
    );

    //--------------------------------------------------------------------------
    // 100 MHz System Clock Generation (T = 10 ns)
    //--------------------------------------------------------------------------
    initial begin
        clk = 1'b0;
        forever #(CLK_HALF) clk = ~clk;
    end

    //--------------------------------------------------------------------------
    // Watchdog Timer (prevents infinite simulation hang)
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
            mon_ready_prev_lsb  <= 1'b0;
            mon_ready_prev_msb  <= 1'b0;
            mon_pdata_prev_lsb  <= {DATA_WIDTH{1'b0}};
            mon_pdata_prev_msb  <= {DATA_WIDTH{1'b0}};
            mon_valid_after_rst <= 1'b0;
        end else begin
            // 1. Control outputs must never be X/Z
            if ((^lsb_tx_ready_o === 1'bx) || (^lsb_tx_serial_valid_o === 1'bx) ||
                (^lsb_tx_done_o  === 1'bx) || (^lsb_rx_data_ready_o   === 1'bx) ||
                (^msb_tx_ready_o === 1'bx) || (^msb_tx_serial_valid_o === 1'bx) ||
                (^msb_tx_done_o  === 1'bx) || (^msb_rx_data_ready_o   === 1'bx)) begin
                total_checks = total_checks + 1;
                fail_count   = fail_count + 1;
                $display("[FAIL] t=%0t ns | Control X/Z detected", $time);
            end else begin
                total_checks = total_checks + 1;
                pass_count   = pass_count + 1;
            end

            // 2. Done implies serial_valid_o && ready_o
            if (lsb_tx_done_o && !(lsb_tx_serial_valid_o && lsb_tx_ready_o)) begin
                total_checks = total_checks + 1;
                fail_count   = fail_count + 1;
                $display("[FAIL] t=%0t ns | LSB tx_done_o without valid & ready", $time);
            end
            if (msb_tx_done_o && !(msb_tx_serial_valid_o && msb_tx_ready_o)) begin
                total_checks = total_checks + 1;
                fail_count   = fail_count + 1;
                $display("[FAIL] t=%0t ns | MSB tx_done_o without valid & ready", $time);
            end

            // 3. rx_data_ready_o must never stay high for 2 consecutive cycles
            if (mon_ready_prev_lsb && lsb_rx_data_ready_o) begin
                total_checks = total_checks + 1;
                fail_count   = fail_count + 1;
                $display("[FAIL] t=%0t ns | LSB rx_data_ready_o wide >1 cycle", $time);
            end
            if (mon_ready_prev_msb && msb_rx_data_ready_o) begin
                total_checks = total_checks + 1;
                fail_count   = fail_count + 1;
                $display("[FAIL] t=%0t ns | MSB rx_data_ready_o wide >1 cycle", $time);
            end

            // 4. rx_p_data_o must hold steady whenever rx_data_ready_o == 0
            if (mon_valid_after_rst && !lsb_rx_data_ready_o) begin
                check_word(lsb_rx_p_data_o, mon_pdata_prev_lsb, "INV: LSB rx_p_data_o hold stability");
            end
            if (mon_valid_after_rst && !msb_rx_data_ready_o) begin
                check_word(msb_rx_p_data_o, mon_pdata_prev_msb, "INV: MSB rx_p_data_o hold stability");
            end

            mon_ready_prev_lsb  <= lsb_rx_data_ready_o;
            mon_ready_prev_msb  <= msb_rx_data_ready_o;
            mon_pdata_prev_lsb  <= lsb_rx_p_data_o;
            mon_pdata_prev_msb  <= msb_rx_p_data_o;
            mon_valid_after_rst <= 1'b1;

            // Capture back-to-back outputs during Suite 3
            if (s3_active != 0) begin
                if (lsb_rx_data_ready_o) begin
                    rx_q_lsb[rx_cnt_lsb] = lsb_rx_p_data_o;
                    rx_cnt_lsb = rx_cnt_lsb + 1;
                end
                if (msb_rx_data_ready_o) begin
                    rx_q_msb[rx_cnt_msb] = msb_rx_p_data_o;
                    rx_cnt_msb = rx_cnt_msb + 1;
                end
            end

            // Capture independent P2S serial bits during Suite 4
            if (s4_active != 0) begin
                if (lsb_tx_serial_valid_o) begin
                    s4_tx_cap_lsb[s4_tx_bits_lsb] = lsb_tx_serial_o;
                    s4_tx_bits_lsb = s4_tx_bits_lsb + 1;
                end
                if (msb_tx_serial_valid_o) begin
                    s4_tx_cap_msb[DATA_WIDTH - 1 - s4_tx_bits_msb] = msb_tx_serial_o;
                    s4_tx_bits_msb = s4_tx_bits_msb + 1;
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
        reg exp_lsb_bit;
        reg exp_msb_bit;
        begin
            // Drive parallel word 1 ns after posedge clk (Cycle 1 setup)
            @(posedge clk);
            #1;
            tx_load_i   = 1'b1;
            tx_p_data_i = word_in;

            if (print_table) begin
                $display("----------------------------------------------------------------------------------------------------");
                $display(" Cycle | load | ready | s_valid | s_out(LSB/MSB) | done | s2p_cnt | data_ready | rx_p_data(LSB/MSB)");
                $display("----------------------------------------------------------------------------------------------------");
            end

            // Cycle 1: Parallel load asserted before Posedge 1
            @(negedge clk);
            if (print_table) begin
                $display("   1   |  %b   |   %b   |    %b    |     %b  /  %b    |  %b   |    %0d    |     %b      |   %b  /  %b",
                         tx_load_i, lsb_tx_ready_o, lsb_tx_serial_valid_o,
                         lsb_tx_serial_o, msb_tx_serial_o, lsb_tx_done_o,
                         u_dut_lsb.u_s2p.bit_cnt_q, lsb_rx_data_ready_o,
                         lsb_rx_p_data_o, msb_rx_p_data_o);
            end
            check_bit(lsb_tx_ready_o, 1'b1, "Cycle1: LSB tx_ready_o high before load");
            check_bit(msb_tx_ready_o, 1'b1, "Cycle1: MSB tx_ready_o high before load");

            // Posedge 1 latches word_in into P2S; deassert tx_load_i in Cycle 2
            @(posedge clk);
            #1;
            tx_load_i   = 1'b0;
            tx_p_data_i = {DATA_WIDTH{1'b0}};

            // Cycles 2..5: 4 valid serial bits shift from P2S into S2P
            for (step = 0; step < DATA_WIDTH; step = step + 1) begin
                @(negedge clk);
                exp_lsb_bit = word_in[step];
                exp_msb_bit = word_in[DATA_WIDTH - 1 - step];

                if (print_table) begin
                    $display("   %0d   |  %b   |   %b   |    %b    |     %b  /  %b    |  %b   |    %0d    |     %b      |   %b  /  %b",
                             step + 2, tx_load_i, lsb_tx_ready_o, lsb_tx_serial_valid_o,
                             lsb_tx_serial_o, msb_tx_serial_o, lsb_tx_done_o,
                             u_dut_lsb.u_s2p.bit_cnt_q, lsb_rx_data_ready_o,
                             lsb_rx_p_data_o, msb_rx_p_data_o);
                end

                check_bit(lsb_tx_serial_valid_o, 1'b1, "Shift: LSB tx_serial_valid_o == 1");
                check_bit(msb_tx_serial_valid_o, 1'b1, "Shift: MSB tx_serial_valid_o == 1");
                check_bit(lsb_tx_serial_o, exp_lsb_bit, "Shift: LSB serial bit order");
                check_bit(msb_tx_serial_o, exp_msb_bit, "Shift: MSB serial bit order");
                check_bit(lsb_rx_data_ready_o, 1'b0, "Shift: LSB rx_data_ready_o low while shifting");
                check_bit(msb_rx_data_ready_o, 1'b0, "Shift: MSB rx_data_ready_o low while shifting");

                if (step < DATA_WIDTH - 1) begin
                    check_bit(lsb_tx_ready_o, 1'b0, "Shift[0..2]: LSB tx_ready_o == 0");
                    check_bit(msb_tx_ready_o, 1'b0, "Shift[0..2]: MSB tx_ready_o == 0");
                    check_bit(lsb_tx_done_o,  1'b0, "Shift[0..2]: LSB tx_done_o == 0");
                    check_bit(msb_tx_done_o,  1'b0, "Shift[0..2]: MSB tx_done_o == 0");
                end else begin
                    check_bit(lsb_tx_ready_o, 1'b1, "Shift[3]: LSB tx_ready_o == 1 on last bit");
                    check_bit(msb_tx_ready_o, 1'b1, "Shift[3]: MSB tx_ready_o == 1 on last bit");
                    check_bit(lsb_tx_done_o,  1'b1, "Shift[3]: LSB tx_done_o == 1 on last bit");
                    check_bit(msb_tx_done_o,  1'b1, "Shift[3]: MSB tx_done_o == 1 on last bit");
                end
            end

            // Cycle 6 (5th cycle after Posedge 1): S2P latches full word & pulses data_ready_o
            @(negedge clk);
            if (print_table) begin
                $display("   6   |  %b   |   %b   |    %b    |     %b  /  %b    |  %b   |    %0d    |     %b      |   %b  /  %b",
                         tx_load_i, lsb_tx_ready_o, lsb_tx_serial_valid_o,
                         lsb_tx_serial_o, msb_tx_serial_o, lsb_tx_done_o,
                         u_dut_lsb.u_s2p.bit_cnt_q, lsb_rx_data_ready_o,
                         lsb_rx_p_data_o, msb_rx_p_data_o);
            end
            check_bit(lsb_tx_serial_valid_o, 1'b0, "Cycle6: LSB tx_serial_valid_o returns 0");
            check_bit(msb_tx_serial_valid_o, 1'b0, "Cycle6: MSB tx_serial_valid_o returns 0");
            check_bit(lsb_tx_serial_o,       1'b0, "Cycle6: LSB tx_serial_o cleared to 0");
            check_bit(msb_tx_serial_o,       1'b0, "Cycle6: MSB tx_serial_o cleared to 0");
            check_bit(lsb_rx_data_ready_o,   1'b1, "Cycle6: LSB rx_data_ready_o 1-cycle pulse");
            check_bit(msb_rx_data_ready_o,   1'b1, "Cycle6: MSB rx_data_ready_o 1-cycle pulse");
            check_word(lsb_rx_p_data_o, word_in, "Cycle6: LSB recovered parallel word");
            check_word(msb_rx_p_data_o, word_in, "Cycle6: MSB recovered parallel word");

            // Cycle 7: Verify rx_data_ready_o drops to 0 and rx_p_data_o holds word_in
            @(negedge clk);
            if (print_table) begin
                $display("   7   |  %b   |   %b   |    %b    |     %b  /  %b    |  %b   |    %0d    |     %b      |   %b  /  %b",
                         tx_load_i, lsb_tx_ready_o, lsb_tx_serial_valid_o,
                         lsb_tx_serial_o, msb_tx_serial_o, lsb_tx_done_o,
                         u_dut_lsb.u_s2p.bit_cnt_q, lsb_rx_data_ready_o,
                         lsb_rx_p_data_o, msb_rx_p_data_o);
                $display("----------------------------------------------------------------------------------------------------");
            end
            check_bit(lsb_rx_data_ready_o, 1'b0, "Cycle7: LSB rx_data_ready_o deasserts after 1 cycle");
            check_bit(msb_rx_data_ready_o, 1'b0, "Cycle7: MSB rx_data_ready_o deasserts after 1 cycle");
            check_word(lsb_rx_p_data_o, word_in, "Cycle7: LSB rx_p_data_o held stable");
            check_word(msb_rx_p_data_o, word_in, "Cycle7: MSB rx_p_data_o held stable");
        end
    endtask

    //--------------------------------------------------------------------------
    // Helper Task: Drive 1 S2P frame on external RX pins with programmable bit gaps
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

                // Insert serial_valid_i = 0 gap cycles with inverted decoy data
                for (g = 0; g < cur_gap; g = g + 1) begin
                    @(posedge clk);
                    #1;
                    lsb_rx_serial_valid_i = 1'b0;
                    msb_rx_serial_valid_i = 1'b0;
                    lsb_rx_serial_i       = ~word_in[bit_idx];
                    msb_rx_serial_i       = ~word_in[DATA_WIDTH - 1 - bit_idx];
                    @(negedge clk);
                    check_bit(lsb_rx_data_ready_o, 1'b0, "Suite4 gap: LSB rx_data_ready_o stays 0");
                    check_bit(msb_rx_data_ready_o, 1'b0, "Suite4 gap: MSB rx_data_ready_o stays 0");
                end

                // Drive valid bit
                @(posedge clk);
                #1;
                lsb_rx_serial_valid_i = 1'b1;
                msb_rx_serial_valid_i = 1'b1;
                lsb_rx_serial_i       = word_in[bit_idx];
                msb_rx_serial_i       = word_in[DATA_WIDTH - 1 - bit_idx];
            end

            // Posedge latching the 4th bit -> immediately drop rx_serial_valid_i to 0 (Review Focus #3)
            @(posedge clk);
            #1;
            lsb_rx_serial_valid_i = 1'b0;
            msb_rx_serial_valid_i = 1'b0;
            lsb_rx_serial_i       = 1'b0;
            msb_rx_serial_i       = 1'b0;

            @(negedge clk);
            check_bit(lsb_rx_data_ready_o, 1'b1, "Suite4: LSB rx_data_ready_o pulses 1 cycle");
            check_bit(msb_rx_data_ready_o, 1'b1, "Suite4: MSB rx_data_ready_o pulses 1 cycle");
            check_word(lsb_rx_p_data_o, word_in, "Suite4: LSB gapped S2P recovered word");
            check_word(msb_rx_p_data_o, word_in, "Suite4: MSB gapped S2P recovered word");

            for (g = 0; g < post_idle; g = g + 1) begin
                @(negedge clk);
                check_bit(lsb_rx_data_ready_o, 1'b0, "Suite4 post-frame: LSB rx_data_ready_o stays 0");
                check_bit(msb_rx_data_ready_o, 1'b0, "Suite4 post-frame: MSB rx_data_ready_o stays 0");
                check_word(lsb_rx_p_data_o, word_in, "Suite4 post-frame: LSB rx_p_data_o held");
                check_word(msb_rx_p_data_o, word_in, "Suite4 post-frame: MSB rx_p_data_o held");
            end
        end
    endtask

    //--------------------------------------------------------------------------
    // Main Verification Stimulus & 5 Test Suites
    //--------------------------------------------------------------------------
    initial begin
        $dumpfile("sim/icarus/converter_core.vcd");
        $dumpvars(0, tb_converter_core);

        total_checks          = 0;
        pass_count            = 0;
        fail_count            = 0;
        s3_active             = 0;
        s4_active             = 0;
        rx_cnt_lsb            = 0;
        rx_cnt_msb            = 0;

        rst_n                 = 1'b0;
        loopback_en_i         = 1'b1;
        tx_load_i             = 1'b0;
        tx_p_data_i           = 4'b0000;
        lsb_rx_serial_valid_i = 1'b0;
        lsb_rx_serial_i       = 1'b0;
        msb_rx_serial_valid_i = 1'b0;
        msb_rx_serial_i       = 1'b0;

        // Check reset values while rst_n == 0
        #(CLK_HALF * 3);
        check_bit(lsb_tx_ready_o,        1'b1, "Reset: LSB tx_ready_o == 1");
        check_bit(msb_tx_ready_o,        1'b1, "Reset: MSB tx_ready_o == 1");
        check_bit(lsb_tx_serial_valid_o, 1'b0, "Reset: LSB tx_serial_valid_o == 0");
        check_bit(msb_tx_serial_valid_o, 1'b0, "Reset: MSB tx_serial_valid_o == 0");
        check_bit(lsb_tx_serial_o,       1'b0, "Reset: LSB tx_serial_o == 0");
        check_bit(msb_tx_serial_o,       1'b0, "Reset: MSB tx_serial_o == 0");
        check_bit(lsb_tx_done_o,         1'b0, "Reset: LSB tx_done_o == 0");
        check_bit(msb_tx_done_o,         1'b0, "Reset: MSB tx_done_o == 0");
        check_bit(lsb_rx_data_ready_o,   1'b0, "Reset: LSB rx_data_ready_o == 0");
        check_bit(msb_rx_data_ready_o,   1'b0, "Reset: MSB rx_data_ready_o == 0");
        check_word(lsb_rx_p_data_o, 4'b0000,   "Reset: LSB rx_p_data_o == 0");
        check_word(msb_rx_p_data_o, 4'b0000,   "Reset: MSB rx_p_data_o == 0");

        // Synchronous reset release
        @(posedge clk);
        #1;
        rst_n = 1'b1;

        //======================================================================
        // SUITE 1: Directed Reference Word 4'b1101 + Asymmetric 4'b1011
        //          (Review Focus #3 & #4)
        //======================================================================
        $display("\n=== [SUITE 1] Directed Reference Test: 4'b1101 & Asymmetric 4'b1011 ===");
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
        // SUITE 3: 0-Bubble Back-to-Back 16-Word Stream (Review Focus #1)
        //          tx_load_i held HIGH continuously while tx_ready_o == 0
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

        rx_cnt_lsb = 0;
        rx_cnt_msb = 0;
        s3_active  = 1;

        // Present Word 0 before first handshake posedge
        @(posedge clk);
        #1;
        tx_load_i   = 1'b1;
        tx_p_data_i = b2b_vec[0];

        // Wait for acceptance of Word 0..15 with tx_load_i held at 1'b1 throughout!
        // During cycles where tx_ready_o == 0, tx_p_data_i already holds b2b_vec[i],
        // proving p2s_4bit never overwrites shift_reg_q while tx_ready_o == 0.
        for (i = 0; i < 16; i = i + 1) begin
            tx_p_data_i = b2b_vec[i];
            @(posedge clk);
            while (lsb_tx_ready_o !== 1'b1) begin
                check_bit(msb_tx_ready_o, 1'b0, "Suite3: MSB tx_ready_o matches LSB busy");
                @(posedge clk);
            end
            check_bit(msb_tx_ready_o, 1'b1, "Suite3: MSB tx_ready_o matches LSB ready");
            #1;
            if (i < 15) begin
                tx_load_i   = 1'b1;
                tx_p_data_i = b2b_vec[i + 1];
            end else begin
                tx_load_i   = 1'b0;
                tx_p_data_i = 4'b0000;
            end
        end

        // Wait exactly 4 remaining shift cycles of Word 15 + 1 latch cycle
        for (cyc = 0; cyc < DATA_WIDTH; cyc = cyc + 1) begin
            @(negedge clk);
            check_bit(lsb_tx_serial_valid_o, 1'b1, "Suite3 tail: LSB tx_serial_valid_o == 1");
            check_bit(msb_tx_serial_valid_o, 1'b1, "Suite3 tail: MSB tx_serial_valid_o == 1");
        end
        // Next negedge: Word 15 rx_data_ready_o pulses and P2S is idle
        @(negedge clk);
        check_bit(lsb_tx_serial_valid_o, 1'b0, "Suite3 end: LSB P2S idle after 64 serial cycles");
        check_bit(msb_tx_serial_valid_o, 1'b0, "Suite3 end: MSB P2S idle after 64 serial cycles");

        s3_active = 0;
        check_int(rx_cnt_lsb, 16, "Suite3: LSB received all 16 back-to-back words");
        check_int(rx_cnt_msb, 16, "Suite3: MSB received all 16 back-to-back words");
        for (i = 0; i < 16; i = i + 1) begin
            check_word(rx_q_lsb[i], b2b_vec[i], "Suite3: LSB back-to-back word match");
            check_word(rx_q_msb[i], b2b_vec[i], "Suite3: MSB back-to-back word match");
        end

        //======================================================================
        // SUITE 4: Safe Mode Switch (loopback_en_i 1->0) + Full-Duplex Bit-Gap
        //          (Review Focus #3 & #5)
        //======================================================================
        $display("\n=== [SUITE 4] Safe Mode Switch & Independent Full-Duplex Bit-Gap ===");
        // Review Focus #5: Wait until BOTH tx_serial_valid_o == 0 and rx_data_ready_o == 0
        @(posedge clk);
        while ((lsb_tx_serial_valid_o !== 1'b0) || (lsb_rx_data_ready_o !== 1'b0)) begin
            @(posedge clk);
        end
        #1;
        loopback_en_i = 1'b0;

        // Concurrently fire P2S (4'b1010) and gapped S2P (4'b1101 with 1,2,3-cycle gaps)
        s4_tx_bits_lsb = 0;
        s4_tx_bits_msb = 0;
        s4_tx_cap_lsb  = 4'b0000;
        s4_tx_cap_msb  = 4'b0000;
        s4_active      = 1;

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
        check_int(s4_tx_bits_lsb, 4, "Suite4: LSB P2S emitted 4 independent serial bits");
        check_int(s4_tx_bits_msb, 4, "Suite4: MSB P2S emitted 4 independent serial bits");
        check_word(s4_tx_cap_lsb, 4'b1010, "Suite4: LSB P2S independent serial payload");
        check_word(s4_tx_cap_msb, 4'b1010, "Suite4: MSB P2S independent serial payload");

        // Wait until completely idle before switching loopback_en_i back to 1
        @(posedge clk);
        while ((lsb_tx_serial_valid_o !== 1'b0) || (lsb_rx_data_ready_o !== 1'b0)) begin
            @(posedge clk);
        end
        #1;
        loopback_en_i = 1'b1;

        //======================================================================
        // SUITE 5: Mid-Frame Async Reset After 3rd Bit & 4'b1101 Recovery
        //          (Review Focus #2)
        //======================================================================
        $display("\n=== [SUITE 5] Mid-Frame Async Reset After 3rd Bit & Recovery ===");
        // Start transmitting 4'b0110 (distinct from 4'b1101)
        @(posedge clk);
        #1;
        tx_load_i   = 1'b1;
        tx_p_data_i = 4'b0110;
        @(posedge clk); // Posedge latches 4'b0110 into P2S
        #1;
        tx_load_i   = 1'b0;
        tx_p_data_i = 4'b0000;

        // Let S2P sample bit 0, bit 1, and bit 2 (3 rising edges -> bit_cnt_q == 3 == LAST_BIT)
        @(posedge clk); // S2P samples 1st bit (bit_cnt_q -> 1)
        @(posedge clk); // S2P samples 2nd bit (bit_cnt_q -> 2)
        @(posedge clk); // S2P samples 3rd bit (bit_cnt_q -> 3, right before rx_data_ready_o!)
        #1;
        check_int(u_dut_lsb.u_s2p.bit_cnt_q, 3, "Suite5 pre-reset: LSB s2p bit_cnt_q == 3");
        check_int(u_dut_msb.u_s2p.bit_cnt_q, 3, "Suite5 pre-reset: MSB s2p bit_cnt_q == 3");

        // Assert asynchronous active-low reset mid-cycle right after 3rd bit!
        #1;
        rst_n = 1'b0;
        #1;
        check_int(u_dut_lsb.u_s2p.bit_cnt_q, 0, "Suite5 async-rst: LSB s2p bit_cnt_q cleared to 0");
        check_int(u_dut_msb.u_s2p.bit_cnt_q, 0, "Suite5 async-rst: MSB s2p bit_cnt_q cleared to 0");
        check_bit(lsb_rx_data_ready_o,   1'b0, "Suite5 async-rst: LSB no spurious rx_data_ready_o");
        check_bit(msb_rx_data_ready_o,   1'b0, "Suite5 async-rst: MSB no spurious rx_data_ready_o");
        check_bit(lsb_tx_serial_valid_o, 1'b0, "Suite5 async-rst: LSB tx_serial_valid_o == 0");
        check_bit(msb_tx_serial_valid_o, 1'b0, "Suite5 async-rst: MSB tx_serial_valid_o == 0");
        check_bit(lsb_tx_ready_o,        1'b1, "Suite5 async-rst: LSB tx_ready_o == 1");
        check_bit(msb_tx_ready_o,        1'b1, "Suite5 async-rst: MSB tx_ready_o == 1");

        // Hold reset across 2 clock edges and verify zero spurious ready pulse
        repeat (2) begin
            @(negedge clk);
            check_bit(lsb_rx_data_ready_o, 1'b0, "Suite5 rst-hold: LSB rx_data_ready_o == 0");
            check_bit(msb_rx_data_ready_o, 1'b0, "Suite5 rst-hold: MSB rx_data_ready_o == 0");
        end

        // Release reset synchronously and transmit 4'b1101 cleanly (no frame slip!)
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
            $display(" RESULT: PASS (All 5 Suites & 5 Review-Focus Corner Cases Verified)");
            $display("====================================================================\n");
            $finish;
        end else begin
            $display(" RESULT: FAIL (%0d checks failed)", fail_count);
            $display("====================================================================\n");
            $finish(1);
        end
    end

endmodule
