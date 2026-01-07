class i2cslave_agent_config extends uvm_object;
    `uvm_object_utils(i2cslave_agent_config)

    virtual i2cslave_intf i2cslave_bus_intf;
    uvm_active_passive_enum is_active = UVM_ACTIVE;
    bit has_functional_coverage = 0;

    bit continue_on_getting_nack = 0;
    bit ack;

    bit drive_individually;
    //constructor
    function new(string name = "i2cslave_agent_config");
        super.new(name);
        if(!uvm_config_db #(virtual i2cslave_intf) :: get(null, "*", "i2cslave_bus", i2cslave_bus_intf))
            `uvm_fatal(get_type_name(), "i2cslave g")
    endfunction


    //Some common methods to be used by this agents components

    //Function to calculate clock period
    function realtime calculate_clock_period();
        realtime clock_period;
        clock_period = ((1.0/`FREQ)*1e9)/1ps; //clock period in ps
        return clock_period;
    endfunction

    //Function to calculate number of clock edge from the time duration
    function int calculate_num_of_clock_edge_from_time(realtime time_in_ps);
        int num_of_clock_edge;
        realtime clock_period;
        clock_period = calculate_clock_period();
        num_of_clock_edge  = $ceil(time_in_ps/clock_period);
        return num_of_clock_edge;
    endfunction

	// A function to set configuration of agent from base test. 
	//Takes two args* . is_active: Indicates whether agent is active or passive, has_functional_coverage: one bit input to include or exclude functional coverage from agent
	function void set_config(uvm_active_passive_enum is_active = UVM_ACTIVE, bit has_functional_coverage = 1);
		this.is_active = is_active;
		this.has_functional_coverage = has_functional_coverage;
	endfunction

endclass