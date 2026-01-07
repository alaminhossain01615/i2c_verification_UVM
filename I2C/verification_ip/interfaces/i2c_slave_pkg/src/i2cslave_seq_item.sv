
class i2cslave_seq_item extends uvm_sequence_item;
    `uvm_object_utils(i2cslave_seq_item)
    rand bit rst;
    rand bit sda;
    rand bit scl;    

    rand logic [6:0] device_addr;
    rand logic [7:0] reg_addr;
    rand logic [7:0] data[];
    rand bit dir;
    rand int num_of_data;

    rand bit read;
    rand drive_state_e drive_state; 
    rand bit with_repeated_start;

    constraint num_of_data_c{soft num_of_data inside {[4:8]};}
    constraint data_arr_size_c{data.size == num_of_data;}


    function new(string name = "i2cslave_seq_item");
        super.new(name);
    endfunction

    // virtual function void print_attr();
    //     $display($sformatf($time,"rst:0x%x sda:0x%x scl:0x%x with_repeated_start:0x%x",rst, sda, scl, with_repeated_start));
    // endfunction
endclass