`timescale 1ns / 1ps

module tb_top_uvm #(
    parameter bit LSB_FIRST = 1'b1
);
    import uvm_pkg::*;
    import conv_pkg::*;
    `include "uvm_macros.svh"

    localparam int DATA_WIDTH = 4;

    logic clk = 1'b0;
    always #5ns clk = ~clk;

    converter_if #(
        .DATA_WIDTH (DATA_WIDTH)
    ) vif (
        .clk (clk)
    );

    converter_top #(
        .DATA_WIDTH (DATA_WIDTH),
        .LSB_FIRST  (LSB_FIRST)
    ) u_dut (
        .clk               (clk),
        .rst_n             (vif.rst_n),
        .loopback_en_i     (vif.loopback_en_i),
        .tx_load_i         (vif.tx_load_i),
        .tx_p_data_i       (vif.tx_p_data_i),
        .tx_ready_o        (vif.tx_ready_o),
        .tx_serial_valid_o (vif.tx_serial_valid_o),
        .tx_serial_o       (vif.tx_serial_o),
        .tx_done_o         (vif.tx_done_o),
        .rx_serial_valid_i (vif.rx_serial_valid_i),
        .rx_serial_i       (vif.rx_serial_i),
        .rx_data_ready_o   (vif.rx_data_ready_o),
        .rx_p_data_o       (vif.rx_p_data_o)
    );

    initial begin
        uvm_config_db#(virtual converter_if #(DATA_WIDTH))::set(null, "*", "vif", vif);
        uvm_config_db#(bit)::set(null, "*", "lsb_first", LSB_FIRST);
        run_test();
    end

endmodule
