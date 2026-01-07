class i2cslave_rst_sequence extends i2cslave_base_sequence;
    `uvm_object_utils(i2cslave_rst_sequence)
    function new(string name = "i2cslave_rst_sequence");
        super.new(name);
    endfunction

    task body();
        `uvm_do_with(req,{  req.rst == 1'b1;});
    endtask
endclass