class i2cslave_base_test extends uvm_test;
    `uvm_component_utils(i2cslave_base_test)

    i2cslave_environment i2cslave_env;
    i2cslave_agent_config i2cslave_agnt_cfg;
    i2cslave_env_config i2cslave_env_cfg;

    //sequence handles
    i2cslave_wrt_rd_sequence wrt_rd_seq;
    i2cslave_rst_sequence rst_seq;
    i2cslave_drive_individually_sequence drv_individually_seq;


    //Constructor function
    function new(string name = "i2cslave_base_test", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_type_name(), "i2cslave base test is constructed", UVM_MEDIUM)
    endfunction

    //build_phase function
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_type_name(), "Inside i2cslave build phase", UVM_MEDIUM)
        
        //configuration creattion
        if(i2cslave_agnt_cfg == null) begin
            i2cslave_agnt_cfg = i2cslave_agent_config :: type_id :: create("i2cslave_agnt_cfg");
        end
        if(i2cslave_env_cfg == null) begin
            i2cslave_env_cfg = i2cslave_env_config :: type_id :: create("i2cslave_env_cfg");
        end
        //set agent configuration here
	    i2cslave_env_cfg.set_config(.has_agent(1), .has_scoreboard(1)); //takes two arguments: has_agent, has_scoreboard
	    i2cslave_agnt_cfg.set_config(.is_active(UVM_ACTIVE), .has_functional_coverage(1));  //takes two arguements: is_active , has_functional_coverage
        /*--------------------------*/
        uvm_config_db #(i2cslave_agent_config) :: set(null, "*", "i2cslave_agnt_cfg", i2cslave_agnt_cfg);
        uvm_config_db #(i2cslave_env_config) :: set(null, "*" , "i2cslave_env_cfg", i2cslave_env_cfg);

        //environment create
        i2cslave_env = i2cslave_environment :: type_id :: create("i2cslave_env", this);
        
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        phase.raise_objection(this);
        `uvm_info(get_type_name,"base_test run phase is started",UVM_HIGH);
        rst_i2c(); // reset i2c
        `uvm_info(get_type_name, "base_test run phase is ended", UVM_HIGH);
        phase.drop_objection(this);
    endtask


    //Task to write data in slave register via i2c. 
    task write_data(input bit with_repeated_start=0, bit[6:0] device_addr, bit[7:0] reg_addr, bit[7:0] data[] = {8'h55,8'hAA,8'h99,8'h66}, bit rndm_data = 0, bit dir = WRITE, bit rndm_num_of_data = 1, int num_of_data=4);
        wrt_rd_seq                      = i2cslave_wrt_rd_sequence::type_id::create("wrt_rd_seq");
        wrt_rd_seq.device_addr          = device_addr;
        wrt_rd_seq.reg_addr             = reg_addr;
        wrt_rd_seq.data_w               = data;
        wrt_rd_seq.rndm_data            = rndm_data;
        wrt_rd_seq.num_of_data          = num_of_data;
        wrt_rd_seq.dir                  = dir;
        wrt_rd_seq.with_repeated_start  = with_repeated_start;
        wrt_rd_seq.rndm_num_of_data     = rndm_num_of_data;
        wrt_rd_seq.start(i2cslave_env.i2cslave_agnt.i2cslave_seqr);
    endtask

    //Task to receive data from slave register via i2c. 
    task read_data(input bit with_repeated_start=0, bit[6:0] device_addr,  bit dir = READ, bit[7:0] reg_addr, int num_of_data=4, bit rndm_num_of_data = 0);
        wrt_rd_seq                      = i2cslave_wrt_rd_sequence::type_id::create("wrt_rd_seq");
        wrt_rd_seq.device_addr          = device_addr;
        wrt_rd_seq.reg_addr             = reg_addr;
        wrt_rd_seq.num_of_data          = num_of_data;
        wrt_rd_seq.rndm_num_of_data     = rndm_num_of_data;
        wrt_rd_seq.with_repeated_start  = with_repeated_start;
        wrt_rd_seq.dir                  = dir;
        wrt_rd_seq.start(i2cslave_env.i2cslave_agnt.i2cslave_seqr);
    endtask

    //Task to drive reset sequence
    task rst_i2c();
        rst_seq = i2cslave_rst_sequence :: type_id :: create("rst_seq");
        rst_seq.start(i2cslave_env.i2cslave_agnt.i2cslave_seqr);
    endtask

    task initiate_start_condition();
        drv_individually_seq                = i2cslave_drive_individually_sequence :: type_id :: create("drv_individually_seq");
        drv_individually_seq.drive_state    = START;
        drv_individually_seq.start(i2cslave_env.i2cslave_agnt.i2cslave_seqr);
    endtask

    task initiate_repeated_start_condition();
        drv_individually_seq                = i2cslave_drive_individually_sequence :: type_id :: create("drv_individually_seq");
        drv_individually_seq.drive_state    = R_START;
        drv_individually_seq.start(i2cslave_env.i2cslave_agnt.i2cslave_seqr);
    endtask

    task initiate_stop_condition();
        drv_individually_seq                = i2cslave_drive_individually_sequence :: type_id :: create("drv_individually_seq");
        drv_individually_seq.drive_state    = STOP;
        drv_individually_seq.start(i2cslave_env.i2cslave_agnt.i2cslave_seqr);
    endtask

    task send_device_addr_with_dir(bit dir = 0, bit[6:0] device_addr = 7'h3c);
        drv_individually_seq                = i2cslave_drive_individually_sequence :: type_id :: create("drv_individually_seq");
        drv_individually_seq.drive_state    = DEVICE_ADDR;
        drv_individually_seq.device_addr    = device_addr;
        drv_individually_seq.dir            = dir;
        drv_individually_seq.start(i2cslave_env.i2cslave_agnt.i2cslave_seqr);
    endtask

    task send_reg_addr(bit[7:0] reg_addr = 8'h0);
        drv_individually_seq                = i2cslave_drive_individually_sequence :: type_id :: create("drv_individually_seq");
        drv_individually_seq.drive_state    = REG_ADDR;
        drv_individually_seq.reg_addr       = reg_addr;
        drv_individually_seq.start(i2cslave_env.i2cslave_agnt.i2cslave_seqr);
    endtask

    task send_write_data(bit[7:0] data[] = {8'h55,8'hAA,8'h99,8'h66}, bit rndm_data = 0, bit dir = WRITE, bit rndm_num_of_data = 1, int num_of_data=4);
        drv_individually_seq                    = i2cslave_drive_individually_sequence :: type_id :: create("drv_individually_seq");
        drv_individually_seq.drive_state        = DATA;
        drv_individually_seq.data_w             = data;
        drv_individually_seq.dir                = WRITE;
        drv_individually_seq.rndm_data          = rndm_data;
        drv_individually_seq.rndm_num_of_data   = rndm_num_of_data;
        drv_individually_seq.num_of_data        = num_of_data;
        drv_individually_seq.start(i2cslave_env.i2cslave_agnt.i2cslave_seqr);
    endtask

    task receive_read_data(bit rndm_data = 0, bit dir = READ, bit rndm_num_of_data = 1, int num_of_data=4);
        drv_individually_seq                    = i2cslave_drive_individually_sequence :: type_id :: create("drv_individually_seq");
        drv_individually_seq.drive_state        = DATA;
        drv_individually_seq.dir                = READ;
        drv_individually_seq.rndm_data          = rndm_data;
        drv_individually_seq.rndm_num_of_data   = rndm_num_of_data;
        drv_individually_seq.num_of_data        = num_of_data;
        drv_individually_seq.start(i2cslave_env.i2cslave_agnt.i2cslave_seqr);
    endtask


endclass