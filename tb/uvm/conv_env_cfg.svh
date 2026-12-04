`ifndef CONV_ENV_CFG_SVH
`define CONV_ENV_CFG_SVH

class conv_env_cfg extends uvm_object;
    `uvm_object_utils(conv_env_cfg)

    virtual converter_if #(4) vif;
    bit                       lsb_first   = 1'b1;
    bit                       loopback_en = 1'b1;
    uvm_active_passive_enum   p2s_active  = UVM_ACTIVE;
    uvm_active_passive_enum   s2p_active  = UVM_ACTIVE;

    function new(string name = "conv_env_cfg");
        super.new(name);
    endfunction
endclass

`endif
