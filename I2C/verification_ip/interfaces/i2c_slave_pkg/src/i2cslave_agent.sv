class i2cslave_agent extends uvm_agent;
    `uvm_component_utils(i2cslave_agent)

    i2cslave_agent_config i2cslave_agnt_cfg;
    i2cslave_driver i2cslave_drvr;
    i2cslave_sequencer i2cslave_seqr;
    i2cslave_monitor i2cslave_mntr;
    i2cslave_trans_coverage i2cslave_trans_cvg;

    //constructor
    function new(string name = "i2cslave_agent", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_type_name(), "i2cslave agent is created", UVM_HIGH)
    endfunction

    //agent build phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_type_name(), "Inside i2cslave agent build phase", UVM_HIGH)

        if(i2cslave_agnt_cfg == null) begin
            if(!uvm_config_db #(i2cslave_agent_config) :: get(null, "", "i2cslave_agnt_cfg", i2cslave_agnt_cfg)) begin
                `uvm_fatal(get_type_name(),"NO agnt_cfg is FOUND"); 
            end
        end

        //Creation of driver monitor and sequencer
        if(i2cslave_agnt_cfg.is_active == UVM_ACTIVE) begin
            //Create driver  and sequencer if agent is active
            i2cslave_drvr = i2cslave_driver :: type_id :: create("i2cslave_drvr", this);
            i2cslave_seqr = i2cslave_sequencer :: type_id :: create("i2cslave_seqr", this);
        end
        if(i2cslave_agnt_cfg.has_functional_coverage) begin
            //create functional coverage
            i2cslave_trans_cvg = i2cslave_trans_coverage :: type_id :: create("i2cslave_trans_cvg", this);
        end

        //create monitor
        i2cslave_mntr = i2cslave_monitor :: type_id :: create("i2cslave_mntr", this);

        //set configuration for driver and monitor
        if(i2cslave_agnt_cfg.is_active == UVM_ACTIVE) begin
            i2cslave_drvr.set_config(i2cslave_agnt_cfg);
        end
        i2cslave_mntr.set_config(i2cslave_agnt_cfg);
    endfunction

    // virtual function void end_of_elaboration_phase(uvm_phase phase);
    //     super.end_of_elaboration_phase(phase);
    //     `uvm_info(get_type_name(), "Inside i2cslave agent end_of_elaboration_phase", UVM_HIGH)
    //     i2cslave_agnt_cfg.i2cslave_bus_intf.set_config(i2cslave_agnt_cfg);
    // endfunction

        /*----------connect phase----------*/
    function void connect_phase(uvm_phase phase);
        //TLM connections
        // Connects the driver and sequencer components only if the apb_agent is active
	    if(i2cslave_agnt_cfg.is_active == UVM_ACTIVE) begin
    	    i2cslave_drvr.seq_item_port.connect(i2cslave_seqr.seq_item_export);
	    end
	  	if(i2cslave_agnt_cfg.has_functional_coverage) begin
		  	i2cslave_mntr.func_cov_port.connect(i2cslave_trans_cvg.analysis_export); 
	  	end
    endfunction
endclass