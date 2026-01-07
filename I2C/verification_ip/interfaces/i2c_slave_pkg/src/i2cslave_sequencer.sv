class i2cslave_sequencer extends uvm_sequencer#(i2cslave_seq_item);
    `uvm_component_utils(i2cslave_sequencer)

    function new(string name = "i2cslave_sequencer", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_type_name, "i2cslave sequencer is created", UVM_HIGH)
    endfunction
endclass