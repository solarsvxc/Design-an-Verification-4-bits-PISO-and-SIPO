`timescale 1ns / 1ps

//------------------------------------------------------------------------------
// Module: s2p_4bit
// Description:
//   Parameterized Serial-to-Parallel (S2P) shift register converter compliant
//   with strict IEEE 1364-2001 (Verilog-2001).
//   Uses (DATA_WIDTH - 1) staging shift flip-flops plus a DATA_WIDTH-bit output
//   holding register so p_data_o remains glitch-free while the next frame shifts
//   in, pulsing data_ready_o high for exactly 1 clock cycle per completed word.
//------------------------------------------------------------------------------
module s2p_4bit #(
    parameter DATA_WIDTH = 4,
    parameter LSB_FIRST  = 1
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  serial_valid_i,
    input  wire                  serial_i,
    output wire                  data_ready_o,
    output wire [DATA_WIDTH-1:0] p_data_o
);

    function integer clog2;
        input integer value;
        integer v;
        begin
            v = value - 1;
            clog2 = 0;
            while (v > 0) begin
                v = v >> 1;
                clog2 = clog2 + 1;
            end
        end
    endfunction

    localparam CNT_W = (DATA_WIDTH > 2) ? clog2(DATA_WIDTH) : 1;
    localparam [31:0] ONE_U32      = 32'd1;
    localparam [31:0] LAST_BIT_U32 = DATA_WIDTH - 1;
    localparam [CNT_W-1:0] CNT_ONE  = ONE_U32[CNT_W-1:0];
    localparam [CNT_W-1:0] LAST_BIT = LAST_BIT_U32[CNT_W-1:0];

    reg [CNT_W-1:0]      bit_cnt_q;
    reg [DATA_WIDTH-2:0] shift_reg_q;
    reg                  data_ready_q;
    reg [DATA_WIDTH-1:0] p_data_q;

    wire [DATA_WIDTH-1:0] next_word;

    assign next_word    = (LSB_FIRST != 0) ? {serial_i, shift_reg_q} : {shift_reg_q, serial_i};
    assign data_ready_o = data_ready_q;
    assign p_data_o     = p_data_q;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            bit_cnt_q    <= {CNT_W{1'b0}};
            shift_reg_q  <= {(DATA_WIDTH-1){1'b0}};
            data_ready_q <= 1'b0;
            p_data_q     <= {DATA_WIDTH{1'b0}};
        end else begin
            data_ready_q <= 1'b0;
            if (serial_valid_i) begin
                if (LSB_FIRST != 0) begin
                    shift_reg_q <= next_word[DATA_WIDTH-1:1];
                end else begin
                    shift_reg_q <= next_word[DATA_WIDTH-2:0];
                end

                if (bit_cnt_q == LAST_BIT) begin
                    p_data_q     <= next_word;
                    data_ready_q <= 1'b1;
                    bit_cnt_q    <= {CNT_W{1'b0}};
                end else begin
                    bit_cnt_q <= bit_cnt_q + CNT_ONE;
                end
            end
        end
    end

endmodule
