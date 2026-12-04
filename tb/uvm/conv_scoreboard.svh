`ifndef CONV_SCOREBOARD_SVH
`define CONV_SCOREBOARD_SVH

`uvm_analysis_imp_decl(_scb_p2s_in)
`uvm_analysis_imp_decl(_scb_p2s_out)
`uvm_analysis_imp_decl(_scb_s2p_in)
`uvm_analysis_imp_decl(_scb_s2p_out)

class conv_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(conv_scoreboard)

    conv_env_cfg cfg;

    uvm_analysis_imp_scb_p2s_in  #(p2s_seq_item, conv_scoreboard) imp_p2s_in;
    uvm_analysis_imp_scb_p2s_out #(p2s_seq_item, conv_scoreboard) imp_p2s_out;
    uvm_analysis_imp_scb_s2p_in  #(s2p_seq_item, conv_scoreboard) imp_s2p_in;
    uvm_analysis_imp_scb_s2p_out #(s2p_seq_item, conv_scoreboard) imp_s2p_out;

    bit [3:0]    p2s_exp_q[$];
    bit [3:0]    s2p_exp_q[$];
    bit [3:0]    e2e_exp_q[$];

    int unsigned p2s_matches = 0;
    int unsigned s2p_matches = 0;
    int unsigned e2e_matches = 0;

    function new(string name = "conv_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        imp_p2s_in  = new("imp_p2s_in",  this);
        imp_p2s_out = new("imp_p2s_out", this);
        imp_s2p_in  = new("imp_s2p_in",  this);
        imp_s2p_out = new("imp_s2p_out", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(conv_env_cfg)::get(this, "", "cfg", cfg) || (cfg == null)) begin
            `uvm_fatal("NOCFG", "conv_scoreboard could not retrieve conv_env_cfg")
        end
    endfunction

    // Flush in-flight partial frames whenever asynchronous reset is asserted
    virtual task run_phase(uvm_phase phase);
        forever begin
            @(negedge cfg.vif.rst_n);
            `uvm_info("SCB_RST", "Async reset detected: flushing in-flight scoreboard queues", UVM_MEDIUM)
            p2s_exp_q.delete();
            s2p_exp_q.delete();
            e2e_exp_q.delete();
            @(posedge cfg.vif.rst_n);
        end
    endtask

    virtual function void write_scb_p2s_in(p2s_seq_item tr);
        p2s_exp_q.push_back(tr.data);
        if (cfg.vif.mon_cb.loopback_en_i === 1'b1) begin
            e2e_exp_q.push_back(tr.data);
        end
    endfunction

    virtual function void write_scb_p2s_out(p2s_seq_item tr);
        bit [3:0] exp;
        if (p2s_exp_q.size() == 0) begin
            `uvm_error("SCB_P2S_UF", $sformatf("Unexpected P2S serial output 4'b%04b with empty queue", tr.data))
            return;
        end
        exp = p2s_exp_q.pop_front();
        if (tr.data !== exp) begin
            `uvm_error("SCB_P2S_MISMATCH",
                       $sformatf("P2S mismatch: expected 4'b%04b (0x%01h), got 4'b%04b (0x%01h)",
                                 exp, exp, tr.data, tr.data))
        end else begin
            p2s_matches++;
        end
    endfunction

    virtual function void write_scb_s2p_in(s2p_seq_item tr);
        s2p_exp_q.push_back(tr.data);
    endfunction

    virtual function void write_scb_s2p_out(s2p_seq_item tr);
        bit [3:0] exp_s2p;
        bit [3:0] exp_e2e;

        // Check Stream 2: S2P serial-in vs parallel-out
        if (s2p_exp_q.size() == 0) begin
            `uvm_error("SCB_S2P_UF", $sformatf("Unexpected S2P parallel output 4'b%04b with empty queue", tr.data))
        end else begin
            exp_s2p = s2p_exp_q.pop_front();
            if (tr.data !== exp_s2p) begin
                `uvm_error("SCB_S2P_MISMATCH",
                           $sformatf("S2P mismatch: expected 4'b%04b (0x%01h), got 4'b%04b (0x%01h)",
                                     exp_s2p, exp_s2p, tr.data, tr.data))
            end else begin
                s2p_matches++;
            end
        end

        // Check Stream 3: End-to-End TX parallel-in vs RX parallel-out in loopback
        if ((cfg.vif.mon_cb.loopback_en_i === 1'b1) || (e2e_exp_q.size() > 0)) begin
            if (e2e_exp_q.size() == 0) begin
                `uvm_error("SCB_E2E_UF", $sformatf("Unexpected E2E loopback output 4'b%04b with empty queue", tr.data))
            end else begin
                exp_e2e = e2e_exp_q.pop_front();
                if (tr.data !== exp_e2e) begin
                    `uvm_error("SCB_E2E_MISMATCH",
                               $sformatf("E2E mismatch: expected 4'b%04b (0x%01h), got 4'b%04b (0x%01h)",
                                         exp_e2e, exp_e2e, tr.data, tr.data))
                end else begin
                    e2e_matches++;
                end
            end
        end
    endfunction

    virtual function void check_phase(uvm_phase phase);
        super.check_phase(phase);
        if (p2s_exp_q.size() != 0) begin
            `uvm_error("SCB_LEFTOVER_P2S", $sformatf("%0d unconsumed P2S items at end of test", p2s_exp_q.size()))
        end
        if (s2p_exp_q.size() != 0) begin
            `uvm_error("SCB_LEFTOVER_S2P", $sformatf("%0d unconsumed S2P items at end of test", s2p_exp_q.size()))
        end
        if (e2e_exp_q.size() != 0) begin
            `uvm_error("SCB_LEFTOVER_E2E", $sformatf("%0d unconsumed E2E items at end of test", e2e_exp_q.size()))
        end
        if ((p2s_matches == 0) || (s2p_matches == 0)) begin
            `uvm_error("SCB_EMPTY", "Scoreboard recorded zero verified transactions")
        end
        `uvm_info("SCB_PASS",
                  $sformatf("Scoreboard summary: P2S=%0d | S2P=%0d | E2E=%0d matches (all queues empty)",
                            p2s_matches, s2p_matches, e2e_matches),
                  UVM_LOW)
    endfunction
endclass

`endif
