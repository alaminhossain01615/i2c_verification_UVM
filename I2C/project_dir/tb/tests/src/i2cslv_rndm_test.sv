class i2cslv_rndm_test extends i2cslave_base_test;
    `uvm_component_utils(i2cslv_rndm_test)

    //constructor function
    function new(string name = "i2cslv_invld_addr_slave_nack_test", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_type_name(),"i2cslv_invld_addr_slave_nack_test is constructed", UVM_HIGH)
    endfunction

    //build phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction

    //run phase
    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
        `uvm_info(get_type_name(),"i2cslv_invld_addr_slave_nack_test is started", UVM_HIGH)
        repeat(`REPEAT_NO) begin
            if($urandom_range(0,1) == 1'b0) begin
                write_data(.with_repeated_start($urandom_range(0,1)), .device_addr(7'h3c), .reg_addr($urandom_range(0,7)) , .rndm_data(1), .rndm_num_of_data(1));
            end
            else begin
                read_data(.with_repeated_start(1'b1), .device_addr(7'h3c), .reg_addr($urandom_range(0,7)), .rndm_num_of_data(1));
            end
        end
        rst_i2c();
        repeat(`REPEAT_NO) begin
            if($urandom_range(0,1) == 1'b0) begin
                write_data(.with_repeated_start($urandom_range(0,1)), .device_addr(7'h3c), .reg_addr($urandom_range(0,7)) , .rndm_data(1), .rndm_num_of_data(1));
            end
            else begin
                read_data(.with_repeated_start(1'b1), .device_addr(7'h3c), .reg_addr($urandom_range(0,7)), .rndm_num_of_data(1));
            end
        end
        phase.drop_objection(this);
    endtask

endclass