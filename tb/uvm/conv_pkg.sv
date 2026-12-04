`timescale 1ns / 1ps

package conv_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "conv_env_cfg.svh"
    `include "p2s_seq_item.svh"
    `include "p2s_driver.svh"
    `include "p2s_monitor.svh"
    `include "p2s_agent.svh"
    `include "s2p_seq_item.svh"
    `include "s2p_driver.svh"
    `include "s2p_monitor.svh"
    `include "s2p_agent.svh"
    `include "conv_scoreboard.svh"
    `include "conv_coverage.svh"
    `include "conv_env.svh"
    `include "conv_sequences.svh"
    `include "conv_tests.svh"
endpackage
