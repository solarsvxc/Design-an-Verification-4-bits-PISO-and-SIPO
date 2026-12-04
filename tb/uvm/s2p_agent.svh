`ifndef S2P_AGENT_SVH
`define S2P_AGENT_SVH

class s2p_agent extends uvm_agent;
    `uvm_component_utils(s2p_agent)

    conv_env_cfg                  cfg;
    uvm_sequencer #(s2p_seq_item) sqr;
    s2p_driver                    drv;
    s2p_monitor                   mon;

    function new(string name = "s2p_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(conv_env_cfg)::get(this, "", "cfg", cfg) || (cfg == null)) begin
            `uvm_fatal("NOCFG", "s2p_agent could not retrieve conv_env_cfg")
        end
        is_active = cfg.s2p_active;

        mon = s2p_monitor::type_id::create("mon", this);
        uvm_config_db#(conv_env_cfg)::set(this, "mon", "cfg", cfg);

        if (is_active == UVM_ACTIVE) begin
            sqr = uvm_sequencer#(s2p_seq_item)::type_id::create("sqr", this);
            drv = s2p_driver::type_id::create("drv", this);
            uvm_config_db#(conv_env_cfg)::set(this, "drv", "cfg", cfg);
        end
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (is_active == UVM_ACTIVE) begin
            drv.seq_item_port.connect(sqr.seq_item_export);
        end
    endfunction
endclass

`endif
