package i2cslave_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    `include "defines.sv"
    `include "src/i2cslave_seq_item.sv"
    `include "src/i2cslave_agent_config.sv"
    `include "src/i2cslave_base_sequence.sv"
    `include "src/i2cslave_rst_sequence.sv"
    `include "src/i2cslave_wrt_rd_sequence.sv"
    `include "src/i2cslave_drive_individually_sequence.sv"
    `include "src/i2cslave_sequencer.sv"
    `include "src/i2cslave_driver.sv"
    `include "src/i2cslave_monitor.sv"
    `include "src/i2cslave_trans_coverage.sv"
    `include "src/i2cslave_agent.sv"
endpackage