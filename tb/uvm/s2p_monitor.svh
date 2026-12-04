`ifndef S2P_MONITOR_SVH
`define S2P_MONITOR_SVH

class s2p_monitor extends uvm_monitor;
    `uvm_component_utils(s2p_monitor)

    conv_env_cfg              cfg;
    virtual converter_if #(4) vif;

    uvm_analysis_port #(s2p_seq_item) ap_in;
    uvm_analysis_port #(s2p_seq_item) ap_out;

    function new(string name = "s2p_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap_in  = new("ap_in",  this);
        ap_out = new("ap_out", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(conv_env_cfg)::get(this, "", "cfg", cfg) || (cfg == null)) begin
            `uvm_fatal("NOCFG", "s2p_monitor could not retrieve conv_env_cfg")
        end
        vif = cfg.vif;
    endfunction

    virtual task run_phase(uvm_phase phase);
        bit [3:0]    ser_word;
        int unsigned gaps[4];
        int unsigned bit_cnt;
        int unsigned cur_gap;
        logic        eff_valid;
        logic        eff_data;

        ser_word = '0;
        bit_cnt  = 0;
        cur_gap  = 0;
        foreach (gaps[i]) gaps[i] = 0;

        forever begin
            @(vif.mon_cb);

            if (!vif.mon_cb.rst_n) begin
                ser_word = '0;
                bit_cnt  = 0;
                cur_gap  = 0;
                foreach (gaps[i]) gaps[i] = 0;
                continue;
            end

            // 1. Sample effective serial link entering u_s2p
            eff_valid = vif.mon_cb.loopback_en_i ? vif.mon_cb.tx_serial_valid_o
                                                 : vif.mon_cb.rx_serial_valid_i;
            eff_data  = vif.mon_cb.loopback_en_i ? vif.mon_cb.tx_serial_o
                                                 : vif.mon_cb.rx_serial_i;

            if (eff_valid === 1'b1) begin
                gaps[bit_cnt] = (bit_cnt == 0) ? 0 : cur_gap;
                cur_gap       = 0;

                if (cfg.lsb_first) begin
                    ser_word[bit_cnt] = eff_data;
                end else begin
                    ser_word[3 - bit_cnt] = eff_data;
                end

                if (bit_cnt == 3) begin
                    s2p_seq_item tr_in = s2p_seq_item::type_id::create("tr_in");
                    tr_in.data = ser_word;
                    foreach (gaps[i]) begin
                        tr_in.bit_gap[i] = (gaps[i] > 3) ? 3 : gaps[i];
                    end
                    ap_in.write(tr_in);
                    bit_cnt  = 0;
                    ser_word = '0;
                    foreach (gaps[i]) gaps[i] = 0;
                end else begin
                    bit_cnt++;
                end
            end else if (bit_cnt > 0) begin
                cur_gap++;
            end

            // 2. Sample parallel output when rx_data_ready_o pulses
            if (vif.mon_cb.rx_data_ready_o === 1'b1) begin
                s2p_seq_item tr_out = s2p_seq_item::type_id::create("tr_out");
                tr_out.data = vif.mon_cb.rx_p_data_o;
                foreach (tr_out.bit_gap[i]) tr_out.bit_gap[i] = 0;
                ap_out.write(tr_out);
            end
        end
    endtask
endclass

`endif
