`ifndef CONV_COVERAGE_SVH
`define CONV_COVERAGE_SVH

`uvm_analysis_imp_decl(_cov_p2s_in)
`uvm_analysis_imp_decl(_cov_s2p_in)
`uvm_analysis_imp_decl(_cov_s2p_out)

class conv_coverage extends uvm_component;
    `uvm_component_utils(conv_coverage)

    conv_env_cfg cfg;

    uvm_analysis_imp_cov_p2s_in  #(p2s_seq_item, conv_coverage) imp_p2s_in;
    uvm_analysis_imp_cov_s2p_in  #(s2p_seq_item, conv_coverage) imp_s2p_in;
    uvm_analysis_imp_cov_s2p_out #(s2p_seq_item, conv_coverage) imp_s2p_out;

    bit [3:0]    cov_tx_data;
    int unsigned cov_idle_cycles;
    bit          cov_loopback_en;
    int unsigned cov_max_bit_gap;
    bit [3:0]    cov_rx_data;

    covergroup cg_p2s_in;
        option.per_instance = 1;

        cp_tx_word: coverpoint cov_tx_data {
            bins ref_1101 = {4'b1101};
            bins corner_0 = {4'h0};
            bins corner_5 = {4'h5};
            bins corner_A = {4'hA};
            bins corner_F = {4'hF};
            bins others[] = {4'h1, 4'h2, 4'h3, 4'h4, 4'h6, 4'h7,
                             4'h8, 4'h9, 4'hB, 4'hC, 4'hE};
        }

        cp_spacing: coverpoint cov_idle_cycles {
            bins back_to_back = {0};
            bins spaced       = {[1:$]};
        }

        cp_mode: coverpoint cov_loopback_en {
            bins independent = {1'b0};
            bins loopback    = {1'b1};
        }
    endgroup

    covergroup cg_s2p_in;
        option.per_instance = 1;

        cp_bit_gap: coverpoint cov_max_bit_gap {
            bins contiguous = {0};
            bins gapped     = {[1:3]};
        }
    endgroup

    covergroup cg_s2p_out;
        option.per_instance = 1;

        cp_rx_word: coverpoint cov_rx_data {
            bins rx_all[] = {[4'h0:4'hF]};
        }
    endgroup

    function new(string name = "conv_coverage", uvm_component parent = null);
        super.new(name, parent);
        imp_p2s_in  = new("imp_p2s_in",  this);
        imp_s2p_in  = new("imp_s2p_in",  this);
        imp_s2p_out = new("imp_s2p_out", this);
        cg_p2s_in   = new();
        cg_s2p_in   = new();
        cg_s2p_out  = new();
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(conv_env_cfg)::get(this, "", "cfg", cfg) || (cfg == null)) begin
            `uvm_fatal("NOCFG", "conv_coverage could not retrieve conv_env_cfg")
        end
    endfunction

    virtual function void write_cov_p2s_in(p2s_seq_item tr);
        cov_tx_data     = tr.data;
        cov_idle_cycles = tr.idle_cycles;
        cov_loopback_en = (cfg.vif.mon_cb.loopback_en_i === 1'b1);
        cg_p2s_in.sample();
    endfunction

    virtual function void write_cov_s2p_in(s2p_seq_item tr);
        int unsigned max_g = 0;
        foreach (tr.bit_gap[i]) begin
            if (tr.bit_gap[i] > max_g) max_g = tr.bit_gap[i];
        end
        cov_max_bit_gap = (max_g > 3) ? 3 : max_g;
        cg_s2p_in.sample();
    endfunction

    virtual function void write_cov_s2p_out(s2p_seq_item tr);
        cov_rx_data = tr.data;
        cg_s2p_out.sample();
    endfunction

    virtual function real get_total_coverage();
        return (cg_p2s_in.get_inst_coverage() +
                cg_s2p_in.get_inst_coverage() +
                cg_s2p_out.get_inst_coverage()) / 3.0;
    endfunction

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV_RPT",
                  $sformatf("Functional Coverage: P2S_IN=%0.2f%% | S2P_IN=%0.2f%% | S2P_OUT=%0.2f%% | TOTAL=%0.2f%%",
                            cg_p2s_in.get_inst_coverage(),
                            cg_s2p_in.get_inst_coverage(),
                            cg_s2p_out.get_inst_coverage(),
                            get_total_coverage()),
                  UVM_LOW)
    endfunction
endclass

`endif
