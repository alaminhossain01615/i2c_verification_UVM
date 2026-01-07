class i2cslv_invld_addr_slave_nack_test extends i2cslave_base_test;
    `uvm_component_utils(i2cslv_invld_addr_slave_nack_test)
    bit [6:0] invld_device_addr;

    //constructor function
    function new(string name = "i2cslv_invld_addr_slave_nack_test", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_type_name(),"i2cslv_invld_addr_slave_nack_test is constructed", UVM_HIGH)
    endfunction

    //build phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
        `uvm_info(get_type_name(),"i2cslv_invld_addr_slave_nack_test is started", UVM_HIGH)
        repeat(`REPEAT_NO) begin
            if(!std::randomize (invld_device_addr) with {invld_device_addr != 7'h3c;}) begin
                `uvm_fatal(get_type_name(),"Invalid device address randomization failed")
            end
            write_data(.with_repeated_start(1'b1), .device_addr(invld_device_addr), .reg_addr(0) , .rndm_data(1), .rndm_num_of_data(0), .num_of_data(1));
            read_data(.with_repeated_start(1'b1), .device_addr(invld_device_addr), .reg_addr(0), .num_of_data(1), .rndm_num_of_data(0));
        end
        phase.drop_objection(this);
    endtask

endclass