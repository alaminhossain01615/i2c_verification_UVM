class sngl_rd_aftr_sngl_wrt_with_rstrt_test extends i2cslave_base_test;
    `uvm_component_utils(sngl_rd_aftr_sngl_wrt_with_rstrt_test)

    //constructor function
    function new(string name = "sngl_rd_aftr_sngl_wrt_with_rstrt_test", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_type_name(),"sngl_rd_aftr_sngl_wrt_with_rstrt_test is constructed", UVM_HIGH)
    endfunction

    //build phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
        `uvm_info(get_type_name(),"sngl_rd_aftr_sngl_wrt_with_rstrt_test is started", UVM_HIGH)
        repeat(`REPEAT_NO) begin
            for(int i = 0; i<= 7; i++) begin
                write_data(.with_repeated_start(1'b1), .device_addr(7'h3c), .reg_addr(i) , .rndm_data(1), .rndm_num_of_data(0), .num_of_data(1));
                read_data(.with_repeated_start(1'b1), .device_addr(7'h3c), .reg_addr(i), .num_of_data(1), .rndm_num_of_data(0));
            end
            for(int i = 0; i<= 7; i=i+2) begin
                write_data(.with_repeated_start(1'b1), .device_addr(7'h3c), .reg_addr(i) , .rndm_data(1), .rndm_num_of_data(0), .num_of_data(1));
                read_data(.with_repeated_start(1'b1), .device_addr(7'h3c), .reg_addr(i), .num_of_data(1), .rndm_num_of_data(0));
            end
            for(int i = 1; i<= 7; i=i+2) begin
                write_data(.with_repeated_start(1'b1), .device_addr(7'h3c), .reg_addr(i) , .rndm_data(1), .rndm_num_of_data(0), .num_of_data(1));
                read_data(.with_repeated_start(1'b1), .device_addr(7'h3c), .reg_addr(i), .num_of_data(1), .rndm_num_of_data(0));
            end
        end
        phase.drop_objection(this);
    endtask

endclass