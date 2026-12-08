`timescale 1ns / 1ps

//------------------------------------------------------------------------------
// Module: tb_converter_gls
// Description:
//   Phase 5C Gate-Level Simulation (GLS) self-checking testbench for the
//   SkyWater 130nm synthesized/post-PnR netlist of converter_top (DATA_WIDTH=4,
//   LSB_FIRST=1). Supports both:
//     1) Functional Gate-Level Netlist (-DFUNCTIONAL -DUNIT_DELAY=#1)
//     2) Timing SDF-Annotated Gate-Level Netlist (-gspecify -DENABLE_SDF)
//
//   Timing discipline (100 MHz, T = 10 ns):
//     - Inputs driven at @(posedge clk); #1.5; (safe hold & setup margin)
//     - Outputs sampled at @(negedge clk);     (5.0 ns after posedge)
//------------------------------------------------------------------------------
module tb_converter_gls;

    localparam real CLK_HALF_PERIOD = 5.0; // 100 MHz (10 ns period)

    reg        clk;
    reg        rst_n;
    reg        loopback_en_i;
    reg        tx_load_i;
    reg  [3:0] tx_p_data_i;
    wire       tx_ready_o;
    wire       tx_serial_valid_o;
    wire       tx_serial_o;
    wire       tx_done_o;
    reg        rx_serial_valid_i;
    reg        rx_serial_i;
    wire       rx_data_ready_o;
    wire [3:0] rx_p_data_o;

    integer total_checks;
    integer pass_count;
    integer fail_count;
    integer i;
    integer b;
    integer g;
    reg [3:0] b2b_vec [0:15];
    reg [3:0] rx_word;
    reg [3:0] tx_word;
    reg [3:0] p2s_cap;

    // Flat gate-level netlist instance (parameters already elaborated in .nl.v)
    converter_top u_dut (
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

`ifdef ENABLE_SDF
    initial begin
        $display("[GLS] Back-annotating SDF file: %s", `SDF_FILE);
        $sdf_annotate(`SDF_FILE, u_dut, , , "TYPICAL");
    end
`endif

    // 100 MHz clock generation
    initial clk = 1'b0;
    always #(CLK_HALF_PERIOD) clk = ~clk;

    // Optional VCD waveform dump
    initial begin
`ifdef VCD_FILE
        $dumpfile(`VCD_FILE);
`else
        $dumpfile("asic/verify/results/converter_gls.vcd");
`endif
        $dumpvars(0, tb_converter_gls);
    end

    // Strict 4-state check helper (catches X/Z immediately)
    task check_bit;
        input        actual;
        input        expected;
        input [255:0] label;
        begin
            total_checks = total_checks + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] t=%0t %0s: expected=%b actual=%b", $time, label, expected, actual);
            end
        end
    endtask

    task check_word;
        input [3:0]   actual;
        input [3:0]   expected;
        input [255:0] label;
        begin
            total_checks = total_checks + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] t=%0t %0s: expected=4'b%04b actual=4'b%04b", $time, label, expected, actual);
            end
        end
    endtask

    task apply_reset;
        begin
            rst_n             = 1'b0;
            tx_load_i         = 1'b0;
            tx_p_data_i       = 4'b0000;
            rx_serial_valid_i = 1'b0;
            rx_serial_i       = 1'b0;
            repeat (3) @(posedge clk);
            @(negedge clk);
            check_bit(tx_ready_o,        1'b1, "rst_tx_ready");
            check_bit(tx_serial_valid_o, 1'b0, "rst_tx_svalid");
            check_bit(tx_done_o,         1'b0, "rst_tx_done");
            check_bit(rx_data_ready_o,   1'b0, "rst_rx_drdy");
            check_word(rx_p_data_o,   4'b0000, "rst_rx_data");
            @(posedge clk);
            #1.5;
            rst_n = 1'b1;
            @(posedge clk);
            #1.5;
        end
    endtask

    // Single loopback transfer with cycle-by-cycle serial & data_ready check
    task run_loopback_word;
        input [3:0] word;
        input       verbose;
        integer k;
        begin
            // Cycle 1: drive tx_load_i = 1 before posedge 1
            tx_load_i   = 1'b1;
            tx_p_data_i = word;
            @(posedge clk); // posedge 1 latches word into P2S
            #1.5;
            tx_load_i   = 1'b0;

            // Cycles 2..5: verify 4 serial bits (LSB-first) + ready/done timing
            for (k = 0; k < 4; k = k + 1) begin
                @(negedge clk);
                if (verbose) begin
                    $display("  [4'b%04b] bit=%0d svalid=%b serial=%b ready=%b done=%b rx_drdy=%b rx_data=4'b%04b",
                             word, k, tx_serial_valid_o, tx_serial_o, tx_ready_o, tx_done_o,
                             rx_data_ready_o, rx_p_data_o);
                end
                check_bit(tx_serial_valid_o, 1'b1, "lb_svalid_high");
                check_bit(tx_serial_o, word[k],    "lb_serial_bit");
                check_bit(tx_done_o, (k == 3) ? 1'b1 : 1'b0, "lb_tx_done");
                check_bit(tx_ready_o, (k == 3) ? 1'b1 : 1'b0, "lb_tx_ready");
                check_bit(rx_data_ready_o, 1'b0,   "lb_rx_drdy_wait");
                @(posedge clk); // S2P samples bit k
                #1.5;
            end

            // Cycle 6: verify 1-cycle data_ready_o pulse and reconstructed word
            @(negedge clk);
            if (verbose) begin
                $display("  [4'b%04b] DONE svalid=%b ready=%b rx_drdy=%b rx_data=4'b%04b",
                         word, tx_serial_valid_o, tx_ready_o, rx_data_ready_o, rx_p_data_o);
            end
            check_bit(tx_serial_valid_o, 1'b0, "lb_svalid_idle");
            check_bit(tx_ready_o,        1'b1, "lb_ready_idle");
            check_bit(rx_data_ready_o,   1'b1, "lb_rx_drdy_pulse");
            check_word(rx_p_data_o,      word, "lb_rx_word_match");

            // Cycle 7: verify data_ready_o deasserts to 0 while rx_p_data_o holds
            @(posedge clk);
            #1.5;
            @(negedge clk);
            check_bit(rx_data_ready_o, 1'b0, "lb_rx_drdy_1cyc");
            check_word(rx_p_data_o,    word, "lb_rx_word_hold");
            @(posedge clk);
            #1.5;
        end
    endtask

    initial begin
        total_checks      = 0;
        pass_count        = 0;
        fail_count        = 0;
        loopback_en_i     = 1'b1;
        tx_load_i         = 1'b0;
        tx_p_data_i       = 4'b0000;
        rx_serial_valid_i = 1'b0;
        rx_serial_i       = 1'b0;

        b2b_vec[0]  = 4'b1101; b2b_vec[1]  = 4'b0110; b2b_vec[2]  = 4'b1010; b2b_vec[3]  = 4'b0101;
        b2b_vec[4]  = 4'b0000; b2b_vec[5]  = 4'b1111; b2b_vec[6]  = 4'b1011; b2b_vec[7]  = 4'b0011;
        b2b_vec[8]  = 4'b1100; b2b_vec[9]  = 4'b0001; b2b_vec[10] = 4'b1000; b2b_vec[11] = 4'b0100;
        b2b_vec[12] = 4'b0010; b2b_vec[13] = 4'b1110; b2b_vec[14] = 4'b0111; b2b_vec[15] = 4'b1001;

        $display("============================================================");
        $display(" Phase 5C Gate-Level Simulation (converter_top Sky130 HD)");
        $display("============================================================");

        apply_reset();

        // ---------------------------------------------------------------------
        // Suite 1: Directed reference word 4'b1101
        // ---------------------------------------------------------------------
        $display("[Suite 1] Directed Reference Vector 4'b1101 (Loopback)");
        run_loopback_word(4'b1101, 1'b1);

        // ---------------------------------------------------------------------
        // Suite 2: Exhaustive 4'h0 .. 4'hF loopback
        // ---------------------------------------------------------------------
        $display("[Suite 2] Exhaustive Loopback 4'h0 .. 4'hF");
        for (i = 0; i < 16; i = i + 1) begin
            run_loopback_word(i[3:0], 1'b0);
        end

        // ---------------------------------------------------------------------
        // Suite 3: 0-Bubble Back-to-Back streaming (16 words, tx_load_i held 1)
        // ---------------------------------------------------------------------
        $display("[Suite 3] 0-Bubble Back-to-Back Streaming (16 words)");
        tx_load_i   = 1'b1;
        tx_p_data_i = b2b_vec[0];
        @(posedge clk); // latches b2b_vec[0]
        #1.5;

        for (i = 0; i < 16; i = i + 1) begin
            // Present next word during Cycles 2..5 (tests Review Focus #1: no overwrite when ready==0)
            if (i < 15) begin
                tx_load_i   = 1'b1;
                tx_p_data_i = b2b_vec[i + 1];
            end else begin
                tx_load_i   = 1'b0;
                tx_p_data_i = 4'b0000;
            end

            for (b = 0; b < 4; b = b + 1) begin
                @(negedge clk);
                check_bit(tx_serial_valid_o, 1'b1, "b2b_svalid");
                check_bit(tx_serial_o, b2b_vec[i][b], "b2b_sbit");
                check_bit(tx_ready_o, (b == 3) ? 1'b1 : 1'b0, "b2b_ready");
                if (i > 0 && b == 0) begin
                    // Cycle 1 of word i coincides with rx_data_ready_o of word i-1
                    check_bit(rx_data_ready_o, 1'b1, "b2b_prev_drdy");
                    check_word(rx_p_data_o, b2b_vec[i - 1], "b2b_prev_word");
                end else begin
                    check_bit(rx_data_ready_o, 1'b0, "b2b_drdy_low");
                end
                @(posedge clk);
                #1.5;
            end
        end

        // Final word b2b_vec[15] emerges on the next cycle
        @(negedge clk);
        check_bit(rx_data_ready_o, 1'b1, "b2b_last_drdy");
        check_word(rx_p_data_o, b2b_vec[15], "b2b_last_word");
        @(posedge clk);
        #1.5;
        @(negedge clk);
        check_bit(rx_data_ready_o, 1'b0, "b2b_end_drdy_low");
        @(posedge clk);
        #1.5;

        // ---------------------------------------------------------------------
        // Suite 4: Independent Full-Duplex + S2P Bit Gaps (loopback_en_i = 0)
        // ---------------------------------------------------------------------
        $display("[Suite 4] Independent Full-Duplex & Serial Bit Gaps (loopback_en_i = 0)");
        loopback_en_i = 1'b0;
        @(posedge clk);
        #1.5;

        tx_word = 4'b1010;
        rx_word = 4'b1101;
        p2s_cap = 4'b0000;

        // Launch P2S on tx_word while feeding rx_word into S2P with gaps
        tx_load_i   = 1'b1;
        tx_p_data_i = tx_word;
        @(posedge clk);
        #1.5;
        tx_load_i   = 1'b0;

        for (b = 0; b < 4; b = b + 1) begin
            // Drive 1 valid serial bit into S2P
            rx_serial_valid_i = 1'b1;
            rx_serial_i       = rx_word[b];
            @(negedge clk);
            if (b == 0) begin
                // Cycle 2: capture P2S bit 0
                check_bit(tx_serial_valid_o, 1'b1, "indep_tx_sv0");
                p2s_cap[0] = tx_serial_o;
            end else if (b == 1) begin
                // Cycle 5: capture P2S bit 3 (final serial bit before P2S returns idle)
                check_bit(tx_serial_valid_o, 1'b1, "indep_tx_sv3");
                check_bit(tx_done_o,         1'b1, "indep_tx_done");
                p2s_cap[3] = tx_serial_o;
            end
            @(posedge clk); // S2P samples rx_word[b]
            #1.5;

            // Insert 1 idle gap cycle (rx_serial_valid_i = 0) between bits
            rx_serial_valid_i = 1'b0;
            rx_serial_i       = ~rx_word[b];
            @(negedge clk);
            if (b == 0) begin
                // Cycle 3: capture P2S bit 1
                check_bit(tx_serial_valid_o, 1'b1, "indep_tx_sv1");
                p2s_cap[1] = tx_serial_o;
            end else if (b == 1) begin
                // Cycle 6: P2S has returned idle
                check_bit(tx_serial_valid_o, 1'b0, "indep_tx_idle");
            end else if (b == 3) begin
                // Immediately after 4th valid bit, data_ready_o pulses high even with rx_serial_valid_i=0
                check_bit(rx_data_ready_o, 1'b1, "indep_rx_drdy");
                check_word(rx_p_data_o, rx_word, "indep_rx_word");
            end
            @(posedge clk);
            #1.5;

            if (b == 0) begin
                // Cycle 4: second idle gap cycle for S2P, capture P2S bit 2
                rx_serial_valid_i = 1'b0;
                @(negedge clk);
                check_bit(tx_serial_valid_o, 1'b1, "indep_tx_sv2");
                p2s_cap[2] = tx_serial_o;
                @(posedge clk);
                #1.5;
            end
        end

        // Next cycle after rx_data_ready_o: verify 1-cycle pulse & held word
        @(negedge clk);
        check_bit(rx_data_ready_o, 1'b0, "indep_rx_drdy_clear");
        check_word(rx_p_data_o, rx_word, "indep_rx_word_hold");
        check_word(p2s_cap,     tx_word, "indep_p2s_word");
        @(posedge clk);
        #1.5;

        // ---------------------------------------------------------------------
        // Suite 5: Mid-Frame Async Reset Recovery (abort after 3rd bit)
        // ---------------------------------------------------------------------
        $display("[Suite 5] Mid-Frame Async Reset Recovery");
        loopback_en_i = 1'b1;
        @(posedge clk);
        #1.5;

        tx_load_i   = 1'b1;
        tx_p_data_i = 4'b0110;
        @(posedge clk);
        #1.5;
        tx_load_i   = 1'b0;

        // Let 3 serial bits shift into S2P, then assert async reset before 4th bit
        repeat (3) begin
            @(posedge clk);
            #1.5;
        end

        rst_n = 1'b0;
        @(negedge clk);
        check_bit(rx_data_ready_o, 1'b0, "midrst_no_spurious_drdy");
        check_bit(tx_ready_o,      1'b1, "midrst_tx_ready");
        repeat (2) @(posedge clk);
        #1.5;
        rst_n = 1'b1;
        @(posedge clk);
        #1.5;

        // Verify clean recovery by sending 4'b1101 immediately after reset
        run_loopback_word(4'b1101, 1'b0);

        $display("============================================================");
        $display(" GLS SUMMARY: TOTAL=%0d PASS=%0d FAIL=%0d", total_checks, pass_count, fail_count);
        if (fail_count == 0) begin
            $display(" GLS_RESULT: PASS");
            $display("============================================================");
            $finish;
        end else begin
            $display(" GLS_RESULT: FAIL");
            $display("============================================================");
            $finish(1);
        end
    end

endmodule
