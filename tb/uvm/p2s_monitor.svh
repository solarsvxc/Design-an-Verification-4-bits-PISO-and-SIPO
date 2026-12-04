`ifndef P2S_MONITOR_SVH
`define P2S_MONITOR_SVH

class p2s_monitor extends uvm_monitor;
    `uvm_component_utils(p2s_monitor)

    conv_env_cfg              cfg;
    virtual converter_if #(4) vif;

    uvm_analysis_port #(p2s_seq_item) ap_in;
    uvm_analysis_port #(p2s_seq_item) ap_out;

    function new(string name = "p2s_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap_in  = new("ap_in",  this);
        ap_out = new("ap_out", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(conv_env_cfg)::get(this, "", "cfg", cfg) || (cfg == null)) begin
            `uvm_fatal("NOCFG", "p2s_monitor could not retrieve conv_env_cfg")
        end
        vif = cfg.vif;
    endfunction

    virtual task run_phase(uvm_phase phase);
        bit [3:0]    ser_word;
        int unsigned bit_cnt;
        int unsigned idle_gap_cnt;
        bit          seen_first_frame;

        ser_word         = '0;
        bit_cnt          = 0;
        idle_gap_cnt     = 0;
        seen_first_frame = 1'b0;

        forever begin
            @(vif.mon_cb);

            if (!vif.mon_cb.rst_n) begin
                ser_word         = '0;
                bit_cnt          = 0;
                idle_gap_cnt     = 0;
                seen_first_frame = 1'b0;
                continue;
            end

            if (!vif.mon_cb.tx_serial_valid_o) begin
                idle_gap_cnt++;
            end

            // 1. Sample parallel input handshake (tx_load_i && tx_ready_o)
            if (vif.mon_cb.tx_load_i && vif.mon_cb.tx_ready_o) begin
                p2s_seq_item tr_in = p2s_seq_item::type_id::create("tr_in");
                tr_in.data        = vif.mon_cb.tx_p_data_i;
                tr_in.idle_cycles = seen_first_frame ? idle_gap_cnt : 1;
                ap_in.write(tr_in);
                idle_gap_cnt     = 0;
                seen_first_frame = 1'b1;
            end

            // 2. Sample 4-bit serial output frame on tx_serial_o
            if (vif.mon_cb.tx_serial_valid_o) begin
                if (cfg.lsb_first) begin
                    ser_word[bit_cnt] = vif.mon_cb.tx_serial_o;
                end else begin
                    ser_word[3 - bit_cnt] = vif.mon_cb.tx_serial_o;
                end

                if (bit_cnt == 3) begin
                    p2s_seq_item tr_out = p2s_seq_item::type_id::create("tr_out");
                    tr_out.data        = ser_word;
                    tr_out.idle_cycles = 0;
                    ap_out.write(tr_out);
                    bit_cnt  = 0;
                    ser_word = '0;
                end else begin
                    bit_cnt++;
                end
            end
        end
    endtask
endclass

`endif
