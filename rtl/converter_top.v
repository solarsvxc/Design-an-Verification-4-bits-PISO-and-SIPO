`timescale 1ns / 1ps

//------------------------------------------------------------------------------
// Module: converter_top
// Description:
//   Synchronous top-level wrapper integrating u_p2s (p2s_4bit) and u_s2p
//   (s2p_4bit) on a shared clock domain.
//   When loopback_en_i == 1'b1, u_p2s serial outputs connect directly to u_s2p
//   serial inputs; when loopback_en_i == 1'b0, P2S and S2P operate as
//   independent full-duplex channels.
//------------------------------------------------------------------------------
module converter_top #(
    parameter DATA_WIDTH = 4,
    parameter LSB_FIRST  = 1
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  loopback_en_i,
    input  wire                  tx_load_i,
    input  wire [DATA_WIDTH-1:0] tx_p_data_i,
    output wire                  tx_ready_o,
    output wire                  tx_serial_valid_o,
    output wire                  tx_serial_o,
    output wire                  tx_done_o,
    input  wire                  rx_serial_valid_i,
    input  wire                  rx_serial_i,
    output wire                  rx_data_ready_o,
    output wire [DATA_WIDTH-1:0] rx_p_data_o
);

    wire s2p_serial_valid;
    wire s2p_serial_data;

    assign s2p_serial_valid = loopback_en_i ? tx_serial_valid_o : rx_serial_valid_i;
    assign s2p_serial_data  = loopback_en_i ? tx_serial_o       : rx_serial_i;

    p2s_4bit #(
        .DATA_WIDTH (DATA_WIDTH),
        .LSB_FIRST  (LSB_FIRST)
    ) u_p2s (
        .clk            (clk),
        .rst_n          (rst_n),
        .load_i         (tx_load_i),
        .p_data_i       (tx_p_data_i),
        .ready_o        (tx_ready_o),
        .serial_valid_o (tx_serial_valid_o),
        .serial_o       (tx_serial_o),
        .done_o         (tx_done_o)
    );

    s2p_4bit #(
        .DATA_WIDTH (DATA_WIDTH),
        .LSB_FIRST  (LSB_FIRST)
    ) u_s2p (
        .clk            (clk),
        .rst_n          (rst_n),
        .serial_valid_i (s2p_serial_valid),
        .serial_i       (s2p_serial_data),
        .data_ready_o   (rx_data_ready_o),
        .p_data_o       (rx_p_data_o)
    );

endmodule
