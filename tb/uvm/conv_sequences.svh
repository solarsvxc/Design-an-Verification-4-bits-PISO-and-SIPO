`ifndef CONV_SEQUENCES_SVH
`define CONV_SEQUENCES_SVH

//------------------------------------------------------------------------------
// 0. P2S Single-Word Sequence (used for targeted directed / reset-victim items)
//------------------------------------------------------------------------------
class p2s_single_seq extends uvm_sequence #(p2s_seq_item);
    `uvm_object_utils(p2s_single_seq)

    bit [3:0]    word        = 4'b1101;
    int unsigned idle_cycles = 2;

    function new(string name = "p2s_single_seq");
        super.new(name);
    endfunction

    virtual task body();
        p2s_seq_item item = p2s_seq_item::type_id::create("item");
        start_item(item);
        item.data        = word;
        item.idle_cycles = idle_cycles;
        finish_item(item);
    endtask
endclass

//------------------------------------------------------------------------------
// 1. P2S Sanity Sequence: Reference 4'b1101 + Asymmetric 4'b1011 + 4'h0..4'hF
//------------------------------------------------------------------------------
class p2s_sanity_seq extends uvm_sequence #(p2s_seq_item);
    `uvm_object_utils(p2s_sanity_seq)

    function new(string name = "p2s_sanity_seq");
        super.new(name);
    endfunction

    virtual task body();
        p2s_seq_item item;
        bit [3:0] directed_words[2] = '{4'b1101, 4'b1011};

        foreach (directed_words[idx]) begin
            item = p2s_seq_item::type_id::create($sformatf("dir_%0d", idx));
            start_item(item);
            item.data        = directed_words[idx];
            item.idle_cycles = 2;
            finish_item(item);
        end

        for (int w = 0; w < 16; w++) begin
            item = p2s_seq_item::type_id::create($sformatf("sweep_%0d", w));
            start_item(item);
            if (!item.randomize() with {
                data == local::w[3:0];
                idle_cycles inside {[1:3]};
            }) begin
                `uvm_fatal("RAND_FAIL", "Failed to randomize p2s_sanity_seq item")
            end
            finish_item(item);
        end
    endtask
endclass

//------------------------------------------------------------------------------
// 2. P2S 0-Bubble Back-to-Back Sequence (idle_cycles == 0 throughout)
//------------------------------------------------------------------------------
class p2s_b2b_seq extends uvm_sequence #(p2s_seq_item);
    `uvm_object_utils(p2s_b2b_seq)

    int unsigned num_extra_rand = 16;

    function new(string name = "p2s_b2b_seq");
        super.new(name);
    endfunction

    virtual task body();
        p2s_seq_item item;
        bit [3:0] header_words[3] = '{4'b1101, 4'b0110, 4'b1010};

        foreach (header_words[idx]) begin
            item = p2s_seq_item::type_id::create($sformatf("b2b_hdr_%0d", idx));
            start_item(item);
            item.data        = header_words[idx];
            item.idle_cycles = 0;
            finish_item(item);
        end

        for (int w = 0; w < 16; w++) begin
            item = p2s_seq_item::type_id::create($sformatf("b2b_all_%0d", w));
            start_item(item);
            item.data        = w[3:0];
            item.idle_cycles = 0;
            finish_item(item);
        end

        for (int unsigned k = 0; k < num_extra_rand; k++) begin
            item = p2s_seq_item::type_id::create($sformatf("b2b_rnd_%0d", k));
            start_item(item);
            if (!item.randomize() with { idle_cycles == 0; }) begin
                `uvm_fatal("RAND_FAIL", "Failed to randomize p2s_b2b_seq item")
            end
            finish_item(item);
        end
    endtask
endclass

//------------------------------------------------------------------------------
// 3. P2S Random Sequence (mixed 0-bubble and spaced idle_cycles)
//------------------------------------------------------------------------------
class p2s_rand_seq extends uvm_sequence #(p2s_seq_item);
    `uvm_object_utils(p2s_rand_seq)

    int unsigned num_items = 24;

    function new(string name = "p2s_rand_seq");
        super.new(name);
    endfunction

    virtual task body();
        p2s_seq_item item;
        for (int unsigned k = 0; k < num_items; k++) begin
            item = p2s_seq_item::type_id::create($sformatf("p2s_rnd_%0d", k));
            start_item(item);
            if (!item.randomize()) begin
                `uvm_fatal("RAND_FAIL", "Failed to randomize p2s_rand_seq item")
            end
            finish_item(item);
        end
    endtask
endclass

//------------------------------------------------------------------------------
// 4. S2P Random Bit-Gap Sequence (independent mode loopback_en_i == 0)
//------------------------------------------------------------------------------
class s2p_rand_gap_seq extends uvm_sequence #(s2p_seq_item);
    `uvm_object_utils(s2p_rand_gap_seq)

    int unsigned num_items = 24;

    function new(string name = "s2p_rand_gap_seq");
        super.new(name);
    endfunction

    virtual task body();
        s2p_seq_item item;
        for (int unsigned k = 0; k < num_items; k++) begin
            item = s2p_seq_item::type_id::create($sformatf("s2p_rnd_%0d", k));
            start_item(item);
            if (!item.randomize()) begin
                `uvm_fatal("RAND_FAIL", "Failed to randomize s2p_rand_gap_seq item")
            end
            finish_item(item);
        end
    endtask
endclass

//------------------------------------------------------------------------------
// 5. S2P Full-Coverage Sequence (guarantees contiguous + gapped 0..F bins)
//------------------------------------------------------------------------------
class s2p_full_cov_seq extends uvm_sequence #(s2p_seq_item);
    `uvm_object_utils(s2p_full_cov_seq)

    function new(string name = "s2p_full_cov_seq");
        super.new(name);
    endfunction

    virtual task body();
        s2p_seq_item item;

        // Pass 1: All 16 words with inter-bit gaps (1..3 cycles)
        for (int w = 0; w < 16; w++) begin
            item = s2p_seq_item::type_id::create($sformatf("s2p_gap_%0d", w));
            start_item(item);
            if (!item.randomize() with {
                data == local::w[3:0];
                bit_gap[0] == 0;
                bit_gap[1] inside {[1:3]};
                bit_gap[2] inside {[1:3]};
                bit_gap[3] inside {[1:3]};
            }) begin
                `uvm_fatal("RAND_FAIL", "Failed to randomize s2p_full_cov_seq gapped item")
            end
            finish_item(item);
        end

        // Pass 2: Contiguous 4'b1101 frame (bit_gap == 0)
        item = s2p_seq_item::type_id::create("s2p_contig_1101");
        start_item(item);
        item.data = 4'b1101;
        foreach (item.bit_gap[i]) item.bit_gap[i] = 0;
        finish_item(item);
    endtask
endclass

`endif
