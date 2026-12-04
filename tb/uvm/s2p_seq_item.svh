`ifndef S2P_SEQ_ITEM_SVH
`define S2P_SEQ_ITEM_SVH

class s2p_seq_item extends uvm_sequence_item;
    rand bit [3:0]    data;
    rand int unsigned bit_gap[4];

    constraint c_bit_gap {
        foreach (bit_gap[i]) {
            bit_gap[i] inside {[0:3]};
        }
    }

    `uvm_object_utils_begin(s2p_seq_item)
        `uvm_field_int(data,           UVM_ALL_ON)
        `uvm_field_sarray_int(bit_gap, UVM_ALL_ON | UVM_DEC)
    `uvm_object_utils_end

    function new(string name = "s2p_seq_item");
        super.new(name);
    endfunction

    virtual function string convert2string();
        return $sformatf("s2p_item(data=4'b%04b [0x%01h], bit_gap={%0d,%0d,%0d,%0d})",
                         data, data, bit_gap[0], bit_gap[1], bit_gap[2], bit_gap[3]);
    endfunction
endclass

`endif
