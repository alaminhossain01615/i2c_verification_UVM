class i2cslave_drive_individually_sequence extends i2cslave_base_sequence;
    `uvm_object_utils(i2cslave_drive_individually_sequence)


    function new(string name = "i2cslave_drive_individually_sequence");
        super.new(name);
    endfunction

    task body();
        `uvm_do_with(req,{  req.rst == 1'b0;
                            req.reg_addr == local::reg_addr;
                            req.device_addr == local::device_addr;
                            req.with_repeated_start == local::with_repeated_start;
                            req.dir == local::dir;
                            req.read == local::read;
                            req.drive_state == local::drive_state;
                            if(!rndm_data) {
                                foreach(data_w[i]){
                                    req.data[i] == data_w[i];
                                }
                            }
                            if(!rndm_num_of_data) {
                                req.num_of_data == local :: num_of_data;
                            }
                        });
    endtask
endclass