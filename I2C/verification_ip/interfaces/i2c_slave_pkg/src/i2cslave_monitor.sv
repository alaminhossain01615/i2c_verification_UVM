class i2cslave_monitor extends uvm_monitor;
    `uvm_component_utils(i2cslave_monitor)

    i2cslave_agent_config cfg;
    virtual i2cslave_intf   intf;
    uvm_analysis_port #(i2cslave_seq_item) i2cslave_mntr_item_port;
    uvm_analysis_port #(i2cslave_seq_item) func_cov_port;

    uvm_event start_condition_e;
    uvm_event stop_condition_e;
    uvm_event repeated_start_condition_e;
    bit repeated_start_detect;
    bit line_busy;

    //constructor function
    function new(string name = "i2cslave_monitor" , uvm_component parent = null);
        super.new(name, parent);
        `uvm_info(get_type_name, "i2cslave monitor is created", UVM_HIGH)
    endfunction

    //build phase of i2cslave monitor
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_type_name(), "Inside i2cslave monitor build phase", UVM_HIGH)
        intf = cfg.i2cslave_bus_intf;
        i2cslave_mntr_item_port = new("i2cslave_mntr_item_port",this);
        func_cov_port = new("func_cov_port",this);
    endfunction

    // i2cslave monitor run phase
    task run_phase(uvm_phase phase);
        i2cslave_seq_item mntr_item;
        bit no_nack = 1;
        bit ack_nack;
        bit wait_for_stp;
        int reg_addr_ptr;
        start_condition_e = new();
        stop_condition_e = new();
        repeated_start_condition_e = new();
        forever begin
            mntr_item = new();
            fork
                begin //On the fly reset monitor
                    do begin
                        @(posedge intf.clk);
                    end while(!intf.rst);
                    mntr_item.rst = intf.rst;
                    repeat(2) @(negedge intf.clk);
                    mntr_item.sda = intf.sda;
                    mntr_item.scl = intf.scl;
                    `uvm_info(get_type_name(),"Reset condition applied", UVM_LOW);
                end
                begin
                    if(!repeated_start_detect) begin
                        //start_condition_e = uvm_event_pool::get_global("start_condition_e");
                        start_condition_e.wait_trigger();
                        `uvm_info(get_type_name(),"Start condition detected", UVM_HIGH)
                    end
                    mntr_item.rst = intf.rst;
                    repeated_start_detect = 1'b0;
                    //monitor_device_address and direction
                    for(int i = 6; i>=0 ;i--) begin
                        @(posedge intf.scl);
                        mntr_item.device_addr[i] = intf.sda;
                    end
                    mntr_item.drive_state = DEVICE_ADDR;
                    @(posedge intf.scl);
                    mntr_item.dir = intf.sda;
                    //monitor ack or nack;
                    @(posedge intf.scl);
                    ack_nack = intf.sda;
                    if(!ack_nack) begin
                        if(mntr_item.device_addr != SLV_ADDR) begin
                            `uvm_error(get_type_name(),"[FAIL] Slave must give NACK upon receving incorrect Slave address but gave ACK")
                        end
                        if(mntr_item.dir) begin
                            int data_idx=1;
                            mntr_item.reg_addr = reg_addr_ptr;
                            while(1) begin
                                logic[7:0] data;
                                for(int i = 7; i>=0; i--) begin
                                    @(posedge intf.scl);
                                    data[i] = intf.sda;
                                end
                                @(posedge intf.scl);
                                ack_nack = intf.sda;
                                mntr_item.data = new[data_idx](mntr_item.data);
                                mntr_item.data[data_idx-1] = data;
                                data_idx++;
                                if(ack_nack) begin
                                    `uvm_info(get_type_name(),"Master sent NACK", UVM_LOW)
                                    break;
                                end
                                else begin
                                    `uvm_info(get_type_name(),"Master sent ACK", UVM_LOW)
                                end
                            end
                        end
                        else begin
                            int data_idx=1;
                            for(int i = 7; i>=0 ;i--) begin
                                @(posedge intf.scl);
                                mntr_item.reg_addr[i] = intf.sda;
                            end
                            // $display($time,"reg_addr = %0h",mntr_item.reg_addr);
                            //monitor ack or nack;
                            @(posedge intf.scl);
                            ack_nack = intf.sda;
                            reg_addr_ptr = mntr_item.reg_addr;
                            while(1) begin
                                logic[7:0] data;
                                for(int i = 7; i>=0; i--) begin
                                    @(posedge intf.scl);
                                    data[i] = intf.sda;
                                end
                                @(posedge intf.scl);
                                ack_nack = intf.sda;
                                if(!ack_nack) begin
                                    mntr_item.data = new[data_idx](mntr_item.data);
                                    mntr_item.data[data_idx-1] = data;
                                    data_idx++;
                                    `uvm_info(get_type_name(),"Slave sent ACK", UVM_LOW)
                                end
                                else begin
                                    `uvm_info(get_type_name(),"Slave sent NACK", UVM_LOW)
                                end
                            end
                        end
                    end
                    else begin
                        if(mntr_item.device_addr != SLV_ADDR) begin
                            `uvm_info(get_type_name(),"[PASS] Slave sent NACK upon receving incorrect Slave address.", UVM_LOW)
                        end
                        wait_for_stp = 1'b1;
                    end
                end
                begin
                    //repeated_start_condition_e = uvm_event_pool::get_global("repeated_start_condition_e");
                    repeated_start_condition_e.wait_trigger();
                    repeated_start_detect = 1'b1;
                    `uvm_info(get_type_name(),"Repeated Start condition detected", UVM_HIGH)
                end
                begin
                    stop_condition_e.wait_trigger();
                end
                forever begin
                    @(intf.sda);
                    if(!line_busy && !intf.scl) begin
                        `uvm_error(get_type_name(), "Expected a start condition before sending any data on sda line")
                        $display("line_busy = %0b",line_busy);
                    end
                end
                forever begin
                    @(negedge intf.sda);
                    if(intf.scl && line_busy) begin
                        repeated_start_detect = 1'b1;
                        if(!wait_for_stp) repeated_start_condition_e.trigger();
                    end
                    else if(intf.scl && !line_busy) begin
                        if(!wait_for_stp) start_condition_e.trigger();
                        line_busy = 1;
                    end
                end
                forever begin
                    //stop_condition_e = uvm_event_pool::get_global("stop_condition_e");
                    //stop_condition_e.wait_trigger();
                    if(intf.sda === 1'bx || intf.sda === 1'bz) begin
                        @(posedge intf.clk);
                        continue;
                    end
                    @(posedge intf.sda);
                    if(intf.scl) begin
                        line_busy = 0;
                        repeated_start_detect = 1'b0;
                        wait_for_stp = 1'b0;
                        stop_condition_e.trigger();
                        `uvm_info(get_type_name(),"Stop condition detected", UVM_HIGH)
                    end
                end
            join_any
            disable fork;
            i2cslave_mntr_item_port.write(mntr_item);
            func_cov_port.write(mntr_item);
        end
    endtask


    function void set_config(i2cslave_agent_config cfg);
        this.cfg = cfg;
    endfunction

endclass