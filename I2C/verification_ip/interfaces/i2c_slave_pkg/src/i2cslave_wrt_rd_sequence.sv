class i2cslave_wrt_rd_sequence extends i2cslave_base_sequence;
    `uvm_object_utils(i2cslave_wrt_rd_sequence)
    function new(string name = "i2cslave_wrt_rd_sequence");
        super.new(name);
    endfunction

    task body();
        `uvm_do_with(req,{  req.rst == 1'b0;
                            req.reg_addr == local::reg_addr;
                            req.device_addr == local::device_addr;
                            req.with_repeated_start == local::with_repeated_start;
                            req.dir == local::dir;
                            req.read == local::read;
                            if(!rndm_data) {
                                foreach(data_w[i]){
                                    req.data[i] == data_w[i];
                                }
                            }
                            if(!rndm_num_of_data) {
                                req.num_of_data == local :: num_of_data;
                            }
                            else {
                                req.num_of_data inside {[1:(8-reg_addr)]};
                            }
                        });
    endtask
endclass