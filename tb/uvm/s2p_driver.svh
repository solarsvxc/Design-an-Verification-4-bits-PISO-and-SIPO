`ifndef S2P_DRIVER_SVH
`define S2P_DRIVER_SVH

class s2p_driver extends uvm_driver #(s2p_seq_item);
    `uvm_component_utils(s2p_driver)

    conv_env_cfg              cfg;
    virtual converter_if #(4) vif;

    function new(string name = "s2p_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(conv_env_cfg)::get(this, "", "cfg", cfg) || (cfg == null)) begin
            `uvm_fatal("NOCFG", "s2p_driver could not retrieve conv_env_cfg")
        end
        vif = cfg.vif;
    endfunction

    virtual task wait_cb_or_rst(output bit rst_seen);
        bit local_rst;
        local_rst = 1'b0;
        fork
            begin
                @(vif.drv_cb);
            end
            begin
                @(negedge vif.rst_n);
                local_rst = 1'b1;
            end
        join_any
        disable fork;
        rst_seen = local_rst || (!vif.rst_n);
    endtask

    virtual task run_phase(uvm_phase phase);
        s2p_seq_item req;
        bit          aborted;
        bit          ser_bit;

        vif.drv_cb.rx_serial_valid_i <= 1'b0;
        vif.drv_cb.rx_serial_i       <= 1'b0;

        forever begin
            while (!vif.rst_n) begin
                vif.drv_cb.rx_serial_valid_i <= 1'b0;
                vif.drv_cb.rx_serial_i       <= 1'b0;
                @(posedge vif.clk);
            end

            seq_item_port.get_next_item(req);
            aborted = 1'b0;

            wait_cb_or_rst(aborted);

            for (int b = 0; (b < 4) && !aborted; b++) begin
                ser_bit = cfg.lsb_first ? req.data[b] : req.data[3 - b];

                // Optional invalid gap cycles before bit b
                for (int unsigned g = 0; (g < req.bit_gap[b]) && !aborted; g++) begin
                    vif.drv_cb.rx_serial_valid_i <= 1'b0;
                    vif.drv_cb.rx_serial_i       <= ~ser_bit;
                    wait_cb_or_rst(aborted);
                end

                if (aborted) break;

                // Present 1 valid serial bit
                vif.drv_cb.rx_serial_valid_i <= 1'b1;
                vif.drv_cb.rx_serial_i       <= ser_bit;
                wait_cb_or_rst(aborted);
            end

            // Deassert serial_valid_i immediately after 4th bit or on reset
            vif.drv_cb.rx_serial_valid_i <= 1'b0;
            vif.drv_cb.rx_serial_i       <= 1'b0;

            seq_item_port.item_done();
        end
    endtask
endclass

`endif
