class i2cslave_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(i2cslave_scoreboard)

    uvm_analysis_imp #(i2cslave_seq_item, i2cslave_scoreboard) i2cslave_mntr_item_export;

    bit direction;
    bit[7:0] reg_addr_ptr;
    logic[7:0] stored_exp_data[bit[7:0]];
    bit[7:0] read_only_mem_addr[] = {8'h4, 8'h5, 8'h6, 8'h7};

    function new(string name="i2cslave_scoreboard", uvm_component parent = null);
        super.new(name,parent);
        `uvm_info(get_type_name(), "i2cslave_scoreboard is created", UVM_HIGH)
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info(get_type_name(),"Inside i2cslave_scoreboard build phase", UVM_HIGH)
        i2cslave_mntr_item_export = new("i2cslave_mntr_item_export", this);
    endfunction

    //configure phase: This phase is used to write the default value and configure the read only memory of scoreboard
    task configure_phase(uvm_phase phase);
        phase.raise_objection(this);
        configure_read_only_regs(.address(8'h4), .data(32'h12345678));
        $display($time,"stored_exp_data = %p",stored_exp_data);
        phase.drop_objection(this);
    endtask

    function void write(i2cslave_seq_item scb_item);
        if((scb_item.device_addr == SLV_ADDR)) begin
            if(!scb_item.dir) begin //If direction is WRITE, the transmitted data will be stored in the memory inside scoreboard
                direction = scb_item.dir;
                reg_addr_ptr = scb_item.reg_addr;
                if(scb_item.data.size()>0) store_exp_data(scb_item.data);
            end
            else begin //If direction is READ, the received data will be matched with the stored value in memory inside scoreboard
                direction = scb_item.dir;
                do_match(scb_item.data);
            end
        end
    endfunction


    function void store_exp_data(logic[7:0] exp_data[]);
        foreach (exp_data[i]) begin
            if(!is_read_only(reg_addr_ptr)) begin //if the targetted register address is a readonly memory. Writing will be ignored
                stored_exp_data[reg_addr_ptr] = exp_data[i];
                `uvm_info(get_type_name(),$sformatf("Write data sent = %0x for register address = %0x",exp_data[i],reg_addr_ptr), UVM_MEDIUM)
            end
            else begin
                `uvm_info(get_type_name(),$sformatf("Write data sent = %0x for register address = %0x,  But data is ignored as address indicates read-only register address",exp_data[i],reg_addr_ptr), UVM_MEDIUM)
            end
            reg_addr_ptr++;
        end
    endfunction

    function void do_match(logic[7:0] act_data[]);
        logic[7:0] exp_data;
        foreach (act_data[i]) begin
            if(!stored_exp_data.exists(reg_addr_ptr)) begin
                exp_data = 8'hx;
            end
            else begin
                exp_data = stored_exp_data[reg_addr_ptr];
            end
            if(act_data[i] === exp_data) begin
                `uvm_info(get_type_name(), $sformatf("[PASS] expected data = %0x \t:: \tactual data = %0x   ||  expected address = %0x \t:: \tactual address = %0x",exp_data, act_data[i], reg_addr_ptr, reg_addr_ptr), UVM_LOW)
            end
            else begin
                `uvm_error(get_type_name(), $sformatf("[FAIL] expected data = %0x \t:: \tactual data = %0x  ||   expected address = %0x \t:: \tactual address = %0x",exp_data, act_data[i], reg_addr_ptr, reg_addr_ptr))
            end
            reg_addr_ptr++;
        end
    endfunction

    task configure_read_only_regs(input bit[7:0] address, bit[31:0] data);
        stored_exp_data[{address[7:2],2'b00}] = data[31:24];
        stored_exp_data[{address[7:2],2'b01}] = data[23:16];
       	stored_exp_data[{address[7:2],2'b10}] = data[15:8];
        stored_exp_data[{address[7:2],2'b11}] = data[7:0];
    endtask

    function bit is_read_only(bit[7:0] address);
        bit[7:0] que[];
        que = read_only_mem_addr.find(x) with (x == address);
        if(que.size()>0) return 1;
        else return 0;
    endfunction

endclass