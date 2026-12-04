`ifndef CONV_ENV_SVH
`define CONV_ENV_SVH

class conv_env extends uvm_env;
    `uvm_component_utils(conv_env)

    conv_env_cfg    cfg;
    p2s_agent       p2s_agt;
    s2p_agent       s2p_agt;
    conv_scoreboard scb;
    conv_coverage   cov;

    function new(string name = "conv_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(conv_env_cfg)::get(this, "", "cfg", cfg) || (cfg == null)) begin
            `uvm_fatal("NOCFG", "conv_env could not retrieve conv_env_cfg")
        end

        p2s_agt = p2s_agent::type_id::create("p2s_agt", this);
        s2p_agt = s2p_agent::type_id::create("s2p_agt", this);
        scb     = conv_scoreboard::type_id::create("scb", this);
        cov     = conv_coverage::type_id::create("cov", this);

        uvm_config_db#(conv_env_cfg)::set(this, "p2s_agt", "cfg", cfg);
        uvm_config_db#(conv_env_cfg)::set(this, "s2p_agt", "cfg", cfg);
        uvm_config_db#(conv_env_cfg)::set(this, "scb",     "cfg", cfg);
        uvm_config_db#(conv_env_cfg)::set(this, "cov",     "cfg", cfg);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        // Scoreboard connections (3 streams)
        p2s_agt.mon.ap_in.connect(scb.imp_p2s_in);
        p2s_agt.mon.ap_out.connect(scb.imp_p2s_out);
        s2p_agt.mon.ap_in.connect(scb.imp_s2p_in);
        s2p_agt.mon.ap_out.connect(scb.imp_s2p_out);

        // Functional coverage connections
        p2s_agt.mon.ap_in.connect(cov.imp_p2s_in);
        s2p_agt.mon.ap_in.connect(cov.imp_s2p_in);
        s2p_agt.mon.ap_out.connect(cov.imp_s2p_out);
    endfunction
endclass

`endif
