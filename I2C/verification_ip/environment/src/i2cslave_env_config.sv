class i2cslave_env_config extends uvm_object;
	`uvm_object_utils(i2cslave_env_config) //to register apb_env_config type in the factory

	bit has_agent = 1;
	bit has_scoreboard = 1;


	function new(string name = "ahbsub_env_cfg");
		super.new(name);
	endfunction

	// A function to set configuration of environment from base test. 
	//Takes two args* . has_agent: Indicates whether environment has agent or not, has_scoreboard: one bit input to include or exclude scoreboard from environment
	function void set_config(bit has_agent = 1, bit has_scoreboard = 1);
		this.has_agent = has_agent;
		this.has_scoreboard = has_scoreboard;
	endfunction


endclass