package i2cslave_tests_pkg;
    import uvm_pkg::*;
    import i2cslave_pkg::*;
    import i2cslave_environment_pkg::*;
    
    `include "uvm_macros.svh"
    `include "defines.sv"
    `include "src/i2cslave_base_test.sv"
    `include "src/sngl_rd_aftr_sngl_wrt_with_stp_test.sv"
    `include "src/sngl_rd_aftr_sngl_wrt_with_rstrt_test.sv"
    `include "src/mltpl_rd_aftr_mltpl_wrt_with_stp_test.sv"
    `include "src/mltpl_rd_aftr_mltpl_wrt_with_rstrt_test.sv"
    `include "src/i2cslv_invld_addr_slave_nack_test.sv"
    `include "src/i2cslv_rndm_test.sv"
endpackage