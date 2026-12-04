`ifndef CONV_TESTS_SVH
`define CONV_TESTS_SVH

//------------------------------------------------------------------------------
// Base Test: Sets up conv_env_cfg from uvm_config_db and 100ns drain time
//------------------------------------------------------------------------------
class conv_base_test extends uvm_test;
    `uvm_component_utils(conv_base_test)

    conv_env                  env;
    conv_env_cfg              cfg;
    virtual converter_if #(4) vif;

    function new(string name = "conv_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void configure_env(conv_env_cfg c);
        // Subclasses override loopback_en / s2p_active as needed
    endfunction

    virtual function void build_phase(uvm_phase phase);
        bit lsb_param = 1'b1;
        super.build_phase(phase);

        if (!uvm_config_db#(virtual converter_if #(4))::get(this, "", "vif", vif) || (vif == null)) begin
            `uvm_fatal("NOVIF", "conv_base_test could not retrieve virtual converter_if")
        end
        void'(uvm_config_db#(bit)::get(this, "", "lsb_first", lsb_param));

        cfg             = conv_env_cfg::type_id::create("cfg");
        cfg.vif         = vif;
        cfg.lsb_first   = lsb_param;
        cfg.loopback_en = 1'b1;
        cfg.p2s_active  = UVM_ACTIVE;
        cfg.s2p_active  = UVM_ACTIVE;
        configure_env(cfg);

        uvm_config_db#(conv_env_cfg)::set(this, "env", "cfg", cfg);
        env = conv_env::type_id::create("env", this);
    endfunction

    virtual task init_dut(int unsigned rst_cycles = 3);
        vif.drv_cb.loopback_en_i <= cfg.loopback_en;
        if (cfg.s2p_active == UVM_PASSIVE) begin
            vif.drv_cb.rx_serial_valid_i <= 1'b0;
            vif.drv_cb.rx_serial_i       <= 1'b0;
        end
        vif.apply_reset(rst_cycles);
    endtask

    virtual task run_phase(uvm_phase phase);
        phase.phase_done.set_drain_time(this, 100ns);
    endtask
endclass

//------------------------------------------------------------------------------
// Test 1: conv_sanity_test — Directed 4'b1101 + Exhaustive 4'h0..4'hF Loopback
//------------------------------------------------------------------------------
class conv_sanity_test extends conv_base_test;
    `uvm_component_utils(conv_sanity_test)

    function new(string name = "conv_sanity_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void configure_env(conv_env_cfg c);
        c.loopback_en = 1'b1;
        c.s2p_active  = UVM_PASSIVE;
    endfunction

    virtual task run_phase(uvm_phase phase);
        p2s_sanity_seq seq;
        super.run_phase(phase);
        phase.raise_objection(this);

        init_dut(3);
        seq = p2s_sanity_seq::type_id::create("seq");
        seq.start(env.p2s_agt.sqr);
        vif.wait_idle();

        phase.drop_objection(this);
    endtask
endclass

//------------------------------------------------------------------------------
// Test 2: conv_back2back_test — 0-Bubble Continuous Back-to-Back Streaming
//------------------------------------------------------------------------------
class conv_back2back_test extends conv_base_test;
    `uvm_component_utils(conv_back2back_test)

    function new(string name = "conv_back2back_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void configure_env(conv_env_cfg c);
        c.loopback_en = 1'b1;
        c.s2p_active  = UVM_PASSIVE;
    endfunction

    virtual task run_phase(uvm_phase phase);
        p2s_b2b_seq seq;
        super.run_phase(phase);
        phase.raise_objection(this);

        init_dut(3);
        seq = p2s_b2b_seq::type_id::create("seq");
        seq.start(env.p2s_agt.sqr);
        vif.wait_idle();

        phase.drop_objection(this);
    endtask
endclass

//------------------------------------------------------------------------------
// Test 3: conv_random_indep_test — Full-Duplex Independent P2S & Gapped S2P
//------------------------------------------------------------------------------
class conv_random_indep_test extends conv_base_test;
    `uvm_component_utils(conv_random_indep_test)

    function new(string name = "conv_random_indep_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void configure_env(conv_env_cfg c);
        c.loopback_en = 1'b0;
        c.s2p_active  = UVM_ACTIVE;
    endfunction

    virtual task run_phase(uvm_phase phase);
        p2s_rand_seq     tx_seq;
        s2p_rand_gap_seq rx_seq;
        super.run_phase(phase);
        phase.raise_objection(this);

        init_dut(3);
        tx_seq = p2s_rand_seq::type_id::create("tx_seq");
        rx_seq = s2p_rand_gap_seq::type_id::create("rx_seq");

        fork
            tx_seq.start(env.p2s_agt.sqr);
            rx_seq.start(env.s2p_agt.sqr);
        join
        vif.wait_idle();

        phase.drop_objection(this);
    endtask
endclass

//------------------------------------------------------------------------------
// Test 4: conv_loopback_reset_test — Mid-Frame Reset After 3rd Bit & Recovery
//------------------------------------------------------------------------------
class conv_loopback_reset_test extends conv_base_test;
    `uvm_component_utils(conv_loopback_reset_test)

    function new(string name = "conv_loopback_reset_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void configure_env(conv_env_cfg c);
        c.loopback_en = 1'b1;
        c.s2p_active  = UVM_PASSIVE;
    endfunction

    virtual task run_phase(uvm_phase phase);
        p2s_single_seq victim_seq;
        p2s_sanity_seq recovery_seq;
        super.run_phase(phase);
        phase.raise_objection(this);

        init_dut(3);

        // Launch a victim frame (4'b0110) and inject async reset right after
        // the 3rd valid serial bit is sampled (before rx_data_ready_o fires).
        fork
            begin : victim_tx_thread
                victim_seq             = p2s_single_seq::type_id::create("victim_seq");
                victim_seq.word        = 4'b0110;
                victim_seq.idle_cycles = 2;
                victim_seq.start(env.p2s_agt.sqr);
            end
            begin : rst_inject_thread
                int unsigned valid_bits_seen = 0;
                while (valid_bits_seen < 3) begin
                    @(posedge vif.clk);
                    if (vif.rst_n && vif.tx_serial_valid_o) begin
                        valid_bits_seen++;
                    end
                end
                // Assert async reset 2ns after 3rd bit clock edge
                #2ns;
                vif.apply_reset(2);
            end
        join

        // Verify clean recovery with 4'b1101 + full 0..F sweep (zero frame slip)
        recovery_seq = p2s_sanity_seq::type_id::create("recovery_seq");
        recovery_seq.start(env.p2s_agt.sqr);
        vif.wait_idle();

        phase.drop_objection(this);
    endtask
endclass

//------------------------------------------------------------------------------
// Test 5: conv_full_cov_test — Safe Mode Transition & 100% Functional Coverage
//------------------------------------------------------------------------------
class conv_full_cov_test extends conv_base_test;
    `uvm_component_utils(conv_full_cov_test)

    function new(string name = "conv_full_cov_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void configure_env(conv_env_cfg c);
        c.loopback_en = 1'b1;
        c.s2p_active  = UVM_ACTIVE;
    endfunction

    virtual task run_phase(uvm_phase phase);
        p2s_sanity_seq   loop_sanity_seq;
        p2s_b2b_seq      loop_b2b_seq;
        p2s_sanity_seq   indep_tx_seq;
        s2p_full_cov_seq indep_rx_seq;

        super.run_phase(phase);
        phase.raise_objection(this);

        // Phase A: Loopback mode (spaced + 0-bubble back-to-back)
        init_dut(3);
        loop_sanity_seq = p2s_sanity_seq::type_id::create("loop_sanity_seq");
        loop_sanity_seq.start(env.p2s_agt.sqr);

        loop_b2b_seq = p2s_b2b_seq::type_id::create("loop_b2b_seq");
        loop_b2b_seq.num_extra_rand = 8;
        loop_b2b_seq.start(env.p2s_agt.sqr);

        // Review Focus #5: Drain completely before toggling loopback_en_i 1 -> 0
        vif.wait_idle();
        vif.set_loopback(1'b0);

        // Phase B: Independent full-duplex mode with inter-bit gaps
        indep_tx_seq = p2s_sanity_seq::type_id::create("indep_tx_seq");
        indep_rx_seq = s2p_full_cov_seq::type_id::create("indep_rx_seq");
        fork
            indep_tx_seq.start(env.p2s_agt.sqr);
            indep_rx_seq.start(env.s2p_agt.sqr);
        join

        vif.wait_idle();
        phase.drop_objection(this);
    endtask

    virtual function void check_phase(uvm_phase phase);
        real total_cov;
        super.check_phase(phase);
        total_cov = env.cov.get_total_coverage();
        if (total_cov < 100.0) begin
            `uvm_error("COV_INCOMPLETE",
                       $sformatf("Expected 100.00%% functional coverage in conv_full_cov_test, got %0.2f%%",
                                 total_cov))
        end
    endfunction
endclass

`endif
