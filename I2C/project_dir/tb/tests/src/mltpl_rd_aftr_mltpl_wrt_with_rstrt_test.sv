class mltpl_rd_aftr_mltpl_wrt_with_rstrt_test extends i2cslave_base_test;
    `uvm_component_utils(mltpl_rd_aftr_mltpl_wrt_with_rstrt_test)

    //constructor function
    function new(string name = "mltpl_rd_aftr_mltpl_wrt_with_rstrt_test", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_type_name(),"mltpl_rd_aftr_mltpl_wrt_with_rstrt_test is constructed", UVM_HIGH)
    endfunction

    //build phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
        `uvm_info(get_type_name(),"mltpl_rd_aftr_mltpl_wrt_with_rstrt_test is started", UVM_HIGH)
        repeat(`REPEAT_NO) begin
            write_data(.with_repeated_start(1'b1), .device_addr(7'h3c), .reg_addr(0) , .rndm_data(1), .rndm_num_of_data(0), .num_of_data(8));
            read_data(.with_repeated_start(1'b1), .device_addr(7'h3c), .reg_addr(0), .num_of_data(8), .rndm_num_of_data(0));
        end
        phase.drop_objection(this);
    endtask

endclass