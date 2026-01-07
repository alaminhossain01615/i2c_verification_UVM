class i2cslave_base_sequence extends uvm_sequence#(i2cslave_seq_item);
    `uvm_object_utils(i2cslave_seq_item)

    logic[6:0] device_addr;
    logic[7:0] reg_addr;
    logic[7:0] data_w[];
    int num_of_data = 4;
    bit with_repeated_start;
    bit dir;
    bit read;
    bit rndm_data;
    bit rndm_num_of_data;
    drive_state_e drive_state;

    function new(string name = "i2cslave_base_sequence");
        super.new(name);
    endfunction


endclass