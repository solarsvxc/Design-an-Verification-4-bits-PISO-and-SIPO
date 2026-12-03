`timescale 1ns / 1ps

//------------------------------------------------------------------------------
// Module: p2s_4bit
// Description:
//   Parameterized Parallel-to-Serial (P2S) shift register converter compliant
//   with strict IEEE 1364-2001 (Verilog-2001).
//   Models a 2:1 static CMOS MUX + positive-edge DFF chain (Weste & Harris,
//   CMOS VLSI Design, 4th Ed., Ch. 3-4) with gated parallel load:
//     do_load = load_i && ready_o
//   Supports 0-bubble back-to-back streaming (DATA_WIDTH cycles/word) and both
//   LSB-first (UART-style) and MSB-first (SPI-style) bit ordering.
//------------------------------------------------------------------------------
module p2s_4bit #(
    parameter DATA_WIDTH = 4,
    parameter LSB_FIRST  = 1
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  load_i,
    input  wire [DATA_WIDTH-1:0] p_data_i,
    output wire                  ready_o,
    output wire                  serial_valid_o,
    output wire                  serial_o,
    output wire                  done_o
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

    reg                  active_q;
    reg [CNT_W-1:0]      bit_cnt_q;
    reg [DATA_WIDTH-1:0] shift_reg_q;

    wire do_load;

    assign ready_o        = (~active_q) || (bit_cnt_q == LAST_BIT);
    assign do_load        = load_i && ready_o;
    assign serial_valid_o = active_q;
    assign serial_o       = (LSB_FIRST != 0) ? shift_reg_q[0] : shift_reg_q[DATA_WIDTH-1];
    assign done_o         = active_q && (bit_cnt_q == LAST_BIT);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            active_q    <= 1'b0;
            bit_cnt_q   <= {CNT_W{1'b0}};
            shift_reg_q <= {DATA_WIDTH{1'b0}};
        end else if (do_load) begin
            active_q    <= 1'b1;
            bit_cnt_q   <= {CNT_W{1'b0}};
            shift_reg_q <= p_data_i;
        end else if (active_q) begin
            if (bit_cnt_q == LAST_BIT) begin
                active_q    <= 1'b0;
                bit_cnt_q   <= {CNT_W{1'b0}};
                shift_reg_q <= {DATA_WIDTH{1'b0}};
            end else begin
                bit_cnt_q <= bit_cnt_q + CNT_ONE;
                if (LSB_FIRST != 0) begin
                    shift_reg_q <= {1'b0, shift_reg_q[DATA_WIDTH-1:1]};
                end else begin
                    shift_reg_q <= {shift_reg_q[DATA_WIDTH-2:0], 1'b0};
                end
            end
        end
    end

endmodule
