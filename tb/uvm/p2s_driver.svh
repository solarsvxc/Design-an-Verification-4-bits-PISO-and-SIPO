`ifndef P2S_DRIVER_SVH
`define P2S_DRIVER_SVH

class p2s_driver extends uvm_driver #(p2s_seq_item);
    `uvm_component_utils(p2s_driver)

    conv_env_cfg              cfg;
    virtual converter_if #(4) vif;
    realtime                  last_cb_time = -1.0;

    function new(string name = "p2s_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(conv_env_cfg)::get(this, "", "cfg", cfg) || (cfg == null)) begin
            `uvm_fatal("NOCFG", "p2s_driver could not retrieve conv_env_cfg")
        end
        vif = cfg.vif;
    endfunction

    virtual task run_phase(uvm_phase phase);
        p2s_seq_item req;
        bit          aborted_by_rst;

        // Drive idle defaults on clocking block outputs
        vif.drv_cb.tx_load_i   <= 1'b0;
        vif.drv_cb.tx_p_data_i <= '0;

        forever begin
            // Wait out active-low reset before pulling a sequence item
            while (!vif.rst_n) begin
                vif.drv_cb.tx_load_i   <= 1'b0;
                vif.drv_cb.tx_p_data_i <= '0;
                @(posedge vif.clk);
            end

            seq_item_port.get_next_item(req);
            aborted_by_rst = 1'b0;

            // Align to drv_cb unless we are continuing 0-bubble at the exact
            // same drv_cb timestamp as the previous item's completion edge.
            if ($realtime != last_cb_time) begin
                @(vif.drv_cb);
                last_cb_time = $realtime;
            end

            if (!vif.rst_n) begin
                vif.drv_cb.tx_load_i   <= 1'b0;
                vif.drv_cb.tx_p_data_i <= '0;
                seq_item_port.item_done();
                continue;
            end

            // Present parallel load request and hold stable until tx_ready_o == 1
            vif.drv_cb.tx_load_i   <= 1'b1;
            vif.drv_cb.tx_p_data_i <= req.data;

            forever begin
                fork
                    begin : wait_cb_branch
                        @(vif.drv_cb);
                        last_cb_time = $realtime;
                    end
                    begin : wait_rst_branch
                        @(negedge vif.rst_n);
                        aborted_by_rst = 1'b1;
                    end
                join_any
                disable fork;

                if (aborted_by_rst || !vif.rst_n) begin
                    aborted_by_rst         = 1'b1;
                    vif.drv_cb.tx_load_i   <= 1'b0;
                    vif.drv_cb.tx_p_data_i <= '0;
                    last_cb_time           = -1.0;
                    break;
                end

                // Handshake succeeded at this posedge when sampled tx_ready_o == 1
                if (vif.drv_cb.tx_ready_o === 1'b1) begin
                    break;
                end
            end

            if (aborted_by_rst) begin
                seq_item_port.item_done();
                continue;
            end

            // Default deassertion (overridden in the same time slot if next
            // item has 0-bubble back-to-back continuation).
            vif.drv_cb.tx_load_i   <= 1'b0;
            vif.drv_cb.tx_p_data_i <= '0;

            if (req.idle_cycles > 0) begin
                repeat (req.idle_cycles) begin
                    if (!vif.rst_n) break;
                    @(vif.drv_cb);
                    last_cb_time = $realtime;
                end
            end

            seq_item_port.item_done();
        end
    endtask
endclass

`endif
