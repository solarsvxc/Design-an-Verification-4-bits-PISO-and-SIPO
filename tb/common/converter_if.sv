`timescale 1ns / 1ps

//------------------------------------------------------------------------------
// Interface: converter_if
// Standard : SystemVerilog IEEE 1800-2017 (Vivado xsim & ModelSim/Questa ready)
// Purpose  : Shared verification interface with race-free clocking blocks
//            (drv_cb / mon_cb), procedural reset helper, and 6 concurrent SVA
//            protocol checks guarded by `ifdef ENABLE_SVA.
//------------------------------------------------------------------------------
interface converter_if #(
    parameter int DATA_WIDTH = 4
) (
    input logic clk
);

    logic                  rst_n;
    logic                  loopback_en_i;
    logic                  tx_load_i;
    logic [DATA_WIDTH-1:0] tx_p_data_i;
    logic                  tx_ready_o;
    logic                  tx_serial_valid_o;
    logic                  tx_serial_o;
    logic                  tx_done_o;
    logic                  rx_serial_valid_i;
    logic                  rx_serial_i;
    logic                  rx_data_ready_o;
    logic [DATA_WIDTH-1:0] rx_p_data_o;

    //--------------------------------------------------------------------------
    // Clocking Blocks (prevents delta-cycle race across xsim / ModelSim / Questa)
    //--------------------------------------------------------------------------
    clocking drv_cb @(posedge clk);
        default input #1step output #1ns;
        output loopback_en_i;
        output tx_load_i;
        output tx_p_data_i;
        output rx_serial_valid_i;
        output rx_serial_i;
        input  rst_n;
        input  tx_ready_o;
        input  tx_serial_valid_o;
        input  tx_serial_o;
        input  tx_done_o;
        input  rx_data_ready_o;
        input  rx_p_data_o;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #1step;
        input rst_n;
        input loopback_en_i;
        input tx_load_i;
        input tx_p_data_i;
        input tx_ready_o;
        input tx_serial_valid_o;
        input tx_serial_o;
        input tx_done_o;
        input rx_serial_valid_i;
        input rx_serial_i;
        input rx_data_ready_o;
        input rx_p_data_o;
    endclocking

    //--------------------------------------------------------------------------
    // Reset & Mode Control Helpers
    //--------------------------------------------------------------------------
    task automatic apply_reset(int unsigned num_cycles = 2);
        rst_n = 1'b0;
        repeat (num_cycles) @(posedge clk);
        #1ns;
        rst_n = 1'b1;
    endtask

    task automatic set_loopback(bit en);
        @(drv_cb);
        drv_cb.loopback_en_i <= en;
        @(drv_cb);
    endtask

    task automatic wait_idle();
        @(mon_cb);
        while (!mon_cb.rst_n || mon_cb.tx_serial_valid_o ||
               mon_cb.rx_data_ready_o || !mon_cb.tx_ready_o) begin
            @(mon_cb);
        end
        // Extra settle cycle so any final rx_data_ready_o pulse has completed
        @(mon_cb);
        while (mon_cb.tx_serial_valid_o || mon_cb.rx_data_ready_o) begin
            @(mon_cb);
        end
    endtask

    //--------------------------------------------------------------------------
    // Concurrent SystemVerilog Assertions (SVA)
    //--------------------------------------------------------------------------
`ifdef ENABLE_SVA
    localparam int SHIFT_MID_CYCLES = DATA_WIDTH - 1;

    // 1. TX Hold Stability: once tx_load_i is asserted while tx_ready_o == 0,
    //    tx_load_i and tx_p_data_i must remain stable until accepted.
    property p_tx_hold_stability;
        @(posedge clk) disable iff (!rst_n)
        (tx_load_i && !tx_ready_o) |=> (tx_load_i && $stable(tx_p_data_i));
    endproperty
    a_tx_hold_stability: assert property (p_tx_hold_stability)
        else $error("[SVA-1] TX hold stability violated while tx_ready_o == 0");

    // 2. Reset State: while rst_n == 0, valid/done/data_ready are 0 and ready is 1.
    property p_reset_state;
        @(posedge clk)
        (!rst_n) |-> (!tx_serial_valid_o && !tx_done_o && !rx_data_ready_o && tx_ready_o);
    endproperty
    a_reset_state: assert property (p_reset_state)
        else $error("[SVA-2] Reset output state violated while rst_n == 0");

    // 3. P2S Frame Structure: handshake produces (DATA_WIDTH-1) non-done valid
    //    cycles followed by 1 valid+done+ready cycle.
    property p_p2s_frame;
        @(posedge clk) disable iff (!rst_n)
        (tx_load_i && tx_ready_o) |=>
            (tx_serial_valid_o && !tx_done_o)[*SHIFT_MID_CYCLES] ##1
            (tx_serial_valid_o && tx_done_o && tx_ready_o);
    endproperty
    a_p2s_frame: assert property (p_p2s_frame)
        else $error("[SVA-3] P2S 4-bit frame timing/done/ready violated");

    // 4. Done Implies Valid: tx_done_o can only assert during a valid serial cycle.
    property p_done_implies_valid;
        @(posedge clk) disable iff (!rst_n)
        tx_done_o |-> (tx_serial_valid_o && tx_ready_o);
    endproperty
    a_done_implies_valid: assert property (p_done_implies_valid)
        else $error("[SVA-4] tx_done_o asserted without tx_serial_valid_o & tx_ready_o");

    // 5a. S2P Data Ready Single-Cycle Pulse: never stays high for 2 cycles.
    property p_s2p_ready_single_pulse;
        @(posedge clk) disable iff (!rst_n)
        rx_data_ready_o |=> !rx_data_ready_o;
    endproperty
    a_s2p_ready_single_pulse: assert property (p_s2p_ready_single_pulse)
        else $error("[SVA-5a] rx_data_ready_o stayed high for more than 1 cycle");

    // 5b. S2P Parallel Output Hold: rx_p_data_o remains stable whenever rx_data_ready_o == 0.
    property p_s2p_data_hold;
        @(posedge clk) disable iff (!rst_n)
        ($past(rst_n) && !rx_data_ready_o) |-> $stable(rx_p_data_o);
    endproperty
    a_s2p_data_hold: assert property (p_s2p_data_hold)
        else $error("[SVA-5b] rx_p_data_o changed while rx_data_ready_o == 0");

    // 6. No X/Z on Active Control or Qualified Data Signals.
    property p_no_xz_ctrl;
        @(posedge clk) disable iff (!rst_n)
        !$isunknown({tx_ready_o, tx_serial_valid_o, tx_done_o, rx_data_ready_o});
    endproperty
    a_no_xz_ctrl: assert property (p_no_xz_ctrl)
        else $error("[SVA-6a] Unknown X/Z detected on control outputs");

    property p_no_xz_tx_serial;
        @(posedge clk) disable iff (!rst_n)
        tx_serial_valid_o |-> !$isunknown(tx_serial_o);
    endproperty
    a_no_xz_tx_serial: assert property (p_no_xz_tx_serial)
        else $error("[SVA-6b] Unknown X/Z on tx_serial_o while tx_serial_valid_o == 1");

    property p_no_xz_rx_pdata;
        @(posedge clk) disable iff (!rst_n)
        rx_data_ready_o |-> !$isunknown(rx_p_data_o);
    endproperty
    a_no_xz_rx_pdata: assert property (p_no_xz_rx_pdata)
        else $error("[SVA-6c] Unknown X/Z on rx_p_data_o while rx_data_ready_o == 1");
`endif

endinterface
