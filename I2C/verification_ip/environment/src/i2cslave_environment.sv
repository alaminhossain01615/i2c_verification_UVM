class i2cslave_environment extends uvm_env;
    `uvm_component_utils(i2cslave_environment)

    i2cslave_agent i2cslave_agnt;
    i2cslave_env_config i2cslave_env_cfg;
    i2cslave_scoreboard i2cslave_scb;

    //contructor
    function new(string name = "i2cslave_environment", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_type_name, "i2cslave environment is created", UVM_HIGH)
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_type_name, "Inside i2cslave environment build phase", UVM_HIGH); 

        if(!uvm_config_db #(i2cslave_env_config)::get(this,"","i2cslave_env_cfg", i2cslave_env_cfg))  // Gets the environment configuration
		    `uvm_fatal(get_type_name(),"NO env_cfg is FOUND");

	    if(i2cslave_env_cfg.has_agent) begin  // Creates ahbsub_agent if specified in configuration
    	    i2cslave_agnt = i2cslave_agent :: type_id :: create("i2cslave_agnt", this);
	    end
	
	    if(i2cslave_env_cfg.has_scoreboard) begin // Creates ahbsub_scb if specified in configuration
    	    i2cslave_scb = i2cslave_scoreboard ::type_id :: create("i2cslave_scb", this);
	    end
    endfunction 

    function void connect_phase(uvm_phase phase);
		if(i2cslave_env_cfg.has_agent && i2cslave_env_cfg.has_scoreboard) begin 	
    		i2cslave_agnt.i2cslave_mntr.i2cslave_mntr_item_port.connect(i2cslave_scb.i2cslave_mntr_item_export);
		end
    endfunction

endclass