`ifndef P2S_SEQ_ITEM_SVH
`define P2S_SEQ_ITEM_SVH

class p2s_seq_item extends uvm_sequence_item;
    rand bit [3:0]    data;
    rand int unsigned idle_cycles;

    constraint c_idle_cycles {
        idle_cycles inside {[0:4]};
    }

    `uvm_object_utils_begin(p2s_seq_item)
        `uvm_field_int(data,        UVM_ALL_ON)
        `uvm_field_int(idle_cycles, UVM_ALL_ON | UVM_DEC)
    `uvm_object_utils_end

    function new(string name = "p2s_seq_item");
        super.new(name);
    endfunction

    virtual function string convert2string();
        return $sformatf("p2s_item(data=4'b%04b [0x%01h], idle_cycles=%0d)",
                         data, data, idle_cycles);
    endfunction
endclass

`endif
