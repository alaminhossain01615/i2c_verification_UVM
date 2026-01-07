class i2cslave_driver extends uvm_driver#(i2cslave_seq_item);
    `uvm_component_utils(i2cslave_driver)
    virtual i2cslave_intf   intf;
    i2cslave_agent_config   cfg;
    
    bit stop_scl_toggle = 1; //control bit to turning on and off the scl toggle
    bit line_busy;
    uvm_event start_condition_e;
    uvm_event stop_condition_e;
    uvm_event repeated_start_condition_e;

    //timing variables
    int clk_edge_t_hd_sta;
    int clk_edge_scl_low_period;
    int clk_edge_scl_high_period;
    int clk_edge_t_su_sta;
    int clk_edge_t_hd_dat; 
    int clk_edge_t_su_dat;
    int clk_edge_t_su_sto;
    int clk_edge_t_buff;

    //constructor
    function new(string name = "i2cslave_driver", uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_type_name(), "i2cslave driver is constructed", UVM_HIGH)
    endfunction
    
    //build phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_type_name(), "Inside i2cslave driver build phase", UVM_HIGH)
        intf = cfg.i2cslave_bus_intf;
    endfunction

    //Run phase of i2cslave driver
    task run_phase(uvm_phase phase);
        calculate_clk_edge_for_timing_variables(); //calculate the number of clock edges required to meet each of the timing variable
        fork
            /*-----generate SCL signal-----*/
            forever begin
                if(!stop_scl_toggle) begin //stop_scl_toggle bit will hold the scl toggle. If a stop conditon is detected scl toggle is stopped
                    intf.scl_c <= 1'b0;
                    repeat(clk_edge_scl_low_period) @(negedge intf.clk);
                    intf.scl_c <= 1'bz;
                    repeat(clk_edge_scl_high_period) @(negedge intf.clk);
                    wait(intf.scl); //wait until the slave releases the scl line during clock stretching
                end
                else begin
                    @(negedge intf.clk);
                end
            end
            /*----------------------------*/
        join_none
        forever begin
            bit ack;
            seq_item_port.get_next_item(req);
            if(req.rst) begin
                reset_i2c();
            end
            else if(!cfg.drive_individually)begin
                if(!line_busy) begin
                    drive_start_condition(); //Drive start condition to start the transfer
                end
                transmit_device_addr_with_dir(req.device_addr); //transmit device address with the write direction
                get_ack_or_nack(ack);
                `uvm_info(get_type_name(), $sformatf("ack/nack sent for device address = %b",ack),UVM_HIGH)
                if(ack && !cfg.continue_on_getting_nack) begin
                    if(req.with_repeated_start) begin
                        drive_repeated_start_condition();
                    end
                    else begin
                        drive_stop_condition();
                    end
                    seq_item_port.item_done();  
                    continue;
                end
                transmit_reg_addr(req.reg_addr);
                get_ack_or_nack(ack);
                `uvm_info(get_type_name(), $sformatf("ack/nack sent for register address = %b",ack),UVM_HIGH)
                if(!req.dir) begin
                    if(!ack || cfg.continue_on_getting_nack) begin
                        transmit_or_receive_data(req);
                    end
                    if(req.with_repeated_start) begin
                        drive_repeated_start_condition();
                    end
                    else begin
                        drive_stop_condition();
                    end
                end
                else begin
                    if(!ack || cfg.continue_on_getting_nack) begin
                        if(req.with_repeated_start) begin
                            drive_repeated_start_condition();
                        end
                        else begin
                            drive_stop_condition();
                            drive_start_condition();
                        end
                        transmit_device_addr_with_dir(req.device_addr, req.dir);
                        get_ack_or_nack(ack);
                    end
                    if(!ack || cfg.continue_on_getting_nack) begin
                        transmit_or_receive_data(req);
                    end
                    drive_stop_condition();
                end
            end
            else begin
                if(req.drive_state == START) begin
                    drive_start_condition();
                end
                else if(req.drive_state == R_START) begin
                    drive_repeated_start_condition();
                end
                else if(req.drive_state == STOP) begin
                    drive_stop_condition();
                end
                else if(req.drive_state == DEVICE_ADDR) begin
                    transmit_device_addr_with_dir(req.device_addr, req.dir);
                    get_ack_or_nack(ack);
                    cfg.ack = ack;
                end
                else if(req.drive_state == REG_ADDR) begin
                    transmit_reg_addr(req.reg_addr);
                    get_ack_or_nack(ack);
                    cfg.ack = ack;
                end
                else begin
                    transmit_or_receive_data(req);
                end
            end
            seq_item_port.item_done();   
        end
    endtask 

    task drive_start_condition();
        wait(intf.scl);
        repeat(clk_edge_t_su_sta) @(negedge intf.clk);
        intf.sda_c <= 1'b0;
        repeat(clk_edge_t_hd_sta) @(negedge intf.clk);
        stop_scl_toggle = 1'b0;
        wait(!intf.scl);
        start_condition_e = uvm_event_pool::get_global("start_condition_e");
        start_condition_e.trigger();
        line_busy = 1'b1;
        `uvm_info(get_type_name(), $sformatf("Start condition"),UVM_HIGH)
    endtask

    task drive_repeated_start_condition();
        wait(!intf.scl);
        repeat(clk_edge_scl_low_period-clk_edge_t_hd_dat) @(negedge intf.clk);
        intf.sda_c <= 1'bz;
        wait(intf.scl);
        repeat(clk_edge_t_su_sta) @(negedge intf.clk);
        intf.sda_c <= 1'b0;
        stop_scl_toggle = 1'b1;
        repeat(clk_edge_t_hd_sta) @(negedge intf.clk);
        stop_scl_toggle = 1'b0;
        wait(!intf.scl);
        repeated_start_condition_e = uvm_event_pool::get_global("repeated_start_condition_e");
        repeated_start_condition_e.trigger();
        // start_condition_e = uvm_event_pool::get_global("start_condition_e");
        // start_condition_e.trigger();
        `uvm_info(get_type_name(), $sformatf("Repeated start condition"),UVM_HIGH)
    endtask

    task drive_stop_condition();
        wait(!intf.scl);
        repeat(clk_edge_scl_low_period-clk_edge_t_hd_dat) @(negedge intf.clk);
        intf.sda_c <= 1'b0;
        wait(intf.scl);
        repeat(clk_edge_t_su_sto) @(negedge intf.clk);
        intf.sda_c <= 1'bz;
        stop_scl_toggle = 1'b1;
        stop_condition_e = uvm_event_pool::get_global("stop_condition_e");
        stop_condition_e.trigger();
        line_busy = 1'b0;
        repeat(clk_edge_t_buff) @(negedge intf.clk);
        `uvm_info(get_type_name(), $sformatf("Stop condition "),UVM_HIGH)
    endtask

    task reset_i2c();
        intf.rst <= 1'b0;
        intf.sda_c <= 1'bz;
        intf.scl_c <= 1'bz;
        @(negedge intf.clk);
        intf.rst <= 1'b1;
        @(negedge intf.clk);
        intf.rst <= 1'b0;
        repeat(2) @(negedge intf.clk);
    endtask

    //task to transmit address with direction
    task transmit_device_addr_with_dir(input bit[6:0] device_addr, bit dir = WRITE);
        for(int i = 6; i>=0; i--) begin
            wait(!intf.scl);
            repeat(clk_edge_scl_low_period-clk_edge_t_hd_dat) @(negedge intf.clk);
            if(device_addr[i] == 0) begin
                intf.sda_c <= device_addr[i];
            end
            else begin
                intf.sda_c <= 1'bz;
            end
            wait(intf.scl);
        end

        //transfer direction
        wait(intf.scl == 1'b0);
        repeat(clk_edge_scl_low_period-clk_edge_t_hd_dat) @(negedge intf.clk);
        if(!dir) begin
            intf.sda_c <= dir;
        end
        else begin
            intf.sda_c <= 1'bz;
        end
        wait(intf.scl);
    endtask

    task transmit_reg_addr(input bit[7:0] reg_addr);
        for(int i = 7; i>=0; i--) begin
            wait(intf.scl == 1'b0);
            repeat(clk_edge_scl_low_period-clk_edge_t_hd_dat) @(negedge intf.clk);
            if(reg_addr[i] == 0) begin
                intf.sda_c <= reg_addr[i];
            end
            else begin
                intf.sda_c <= 1'bz;
            end
            wait(intf.scl == 1'b1);
        end
    endtask

    task transmit_or_receive_data(input i2cslave_seq_item req);
        bit ack;
        if(!req.dir) begin
            for(int i = 0; i<req.data.size(); i++) begin
                for(int j = 7; j>=0; j--) begin
                    wait(intf.scl == 1'b0);
                    repeat(clk_edge_scl_low_period-clk_edge_t_hd_dat) @(negedge intf.clk);
                    if(req.data[i][j] == 0) begin
                        intf.sda_c <= req.data[i][j];
                    end
                    else begin
                        intf.sda_c <= 1'bz;
                    end
                    wait(intf.scl);
                end
                get_ack_or_nack(ack);
                cfg.ack = ack;
                if(ack && !cfg.continue_on_getting_nack) begin
                    break;
                end
                //`uvm_info(get_type_name(), $sformatf("ack/nack sent for transmitted data = %b",ack),UVM_HIGH)
            end
        end
        else begin
            // num_of_data = req.num_of_read_data;
            for(int i = 0; i<req.num_of_data; i++) begin
                for(int j = 7; j>=0; j--) begin
                    wait(intf.scl == 1'b0);
                    wait(intf.scl == 1'b1);
                end
                if(i==req.num_of_data-1) begin
                    wait(!intf.scl);
                    intf.sda_c <= 1'bz;
                    wait(intf.scl);
                end
                else begin
                    wait(!intf.scl);
                    repeat(clk_edge_scl_low_period-clk_edge_t_hd_dat) @(negedge intf.clk);
                    intf.sda_c <= ACK;
                    wait(intf.scl);
                    wait(!intf.scl);
                    repeat(clk_edge_t_hd_dat) @(negedge intf.clk);
                    intf.sda_c <= 1'bz;
                end
            end
        end
    endtask

    task get_ack_or_nack(output bit ack);
        wait(!intf.scl);
        repeat(clk_edge_scl_low_period-clk_edge_t_hd_dat) @(negedge intf.clk);
        intf.sda_c <= 1'bz;
        wait(intf.scl);
        if(!intf.sda) begin
            ack = ACK;
        end
        else begin
            ack = NACK;
        end
        cfg.ack = ack;
    endtask

    //Function to calculate number of clock edges for each time variable 
    function void calculate_clk_edge_for_timing_variables();
        clk_edge_t_hd_sta           = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(T_HD_STA/1ps));
        clk_edge_scl_low_period     = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(SCL_LOW_PERIOD/1ps));
        clk_edge_scl_high_period    = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(SCL_HIGH_PERIOD/1ps));
        clk_edge_t_su_sta           = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(T_SU_STA/1ps));
        clk_edge_t_hd_dat           = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(T_HD_DAT/1ps));
        clk_edge_t_su_dat           = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(T_SU_DAT/1ps));
        clk_edge_t_su_sto           = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(T_SU_STO/1ps));
        clk_edge_t_buff             = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(T_BUFF/1ps));
        // `uvm_info(get_type_name(),$sformatf("t_hd_sta = %f in ps and %f in ns, Number of clock edge for t_hd_sta = %0d",T_HD_STA/1ps, T_HD_STA, clk_edge_t_hd_sta), UVM_FULL)
        // `uvm_info(get_type_name(),$sformatf("scl_low_period = %f in ps and %f in ns, Number of clock edge for scl_low_period = %0d",SCL_LOW_PERIOD/1ps, SCL_LOW_PERIOD, clk_edge_scl_low_period), UVM_FULL)
        // `uvm_info(get_type_name(),$sformatf("scl_high_period = %f in ps and %f in ns, Number of clock edge for scl_high_period = %0d",SCL_HIGH_PERIOD/1ps, SCL_HIGH_PERIOD, clk_edge_scl_high_period), UVM_FULL)
        // `uvm_info(get_type_name(),$sformatf("t_su_sta = %f in ps and %f in ns, Number of clock edge for t_su_sta = %0d",T_SU_STA/1ps, T_SU_STA, clk_edge_t_su_sta), UVM_FULL)
        // `uvm_info(get_type_name(),$sformatf("t_hd_dat = %f in ps and %f in ns, Number of clock edge for t_hd_dat = %0d",T_HD_DAT/1ps, T_HD_DAT, clk_edge_t_hd_dat), UVM_FULL)
        // `uvm_info(get_type_name(),$sformatf("t_su_dat = %f in ps and %f in ns, Number of clock edge for t_su_dat = %0d",T_SU_DAT/1ps, T_SU_DAT, clk_edge_t_su_dat), UVM_FULL)
        // `uvm_info(get_type_name(),$sformatf("t_su_sto = %f in ps and %f in ns, Number of clock edge for t_su_sto = %0d",T_SU_STO/1ps, T_SU_STO, clk_edge_t_su_sto), UVM_FULL)
        // `uvm_info(get_type_name(),$sformatf("t_buff = %f in ps and %f in ns, Number of clock edge for t_buff = %0d",T_BUFF/1ps, T_BUFF, clk_edge_t_buff), UVM_FULL)
    endfunction

    function void set_config(i2cslave_agent_config cfg);
        this.cfg = cfg;
    endfunction

endclass