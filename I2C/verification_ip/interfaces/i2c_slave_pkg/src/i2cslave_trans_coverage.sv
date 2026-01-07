class i2cslave_trans_coverage extends uvm_subscriber#(i2cslave_seq_item);
    `uvm_component_utils(i2cslave_trans_coverage)

    covergroup cg with function sample(i2cslave_seq_item items, int idx = 0);
        RST_cp : coverpoint items.rst                   iff(idx==0)   {bins rst_low = {0};
                                                                       bins rst_high = {1};}
        REG_ADDR_cp : coverpoint items.reg_addr         iff(idx==0 && !items.rst)   {bins reg_address[8] = {[0:7]};}
        DEVICE_ADDR_cp : coverpoint items.device_addr   iff(idx == 0 && !items.rst) {bins device_address = {7'h3c};}
        DIR_cp : coverpoint items.dir                   iff(idx == 0 && !items.rst) {bins WRITE = {0};
                                                                                     bins READ = {1};}
        DATA_cp : coverpoint items.data[idx]            iff(!items.rst)             {bins data[16] = {[0:255]};}
        DATA_REG_ADDR_cp : coverpoint items.data[0]     iff(idx == 0 && !items.rst) {bins data[16] = {[0:255]};}           

        DIR_X_DEVICE_ADDR_X_REG_ADDR_X_DATA : cross REG_ADDR_cp,DEVICE_ADDR_cp,DIR_cp,DATA_REG_ADDR_cp;
    endgroup

    function new(string name = "i2cslave_trans_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg = new();
    endfunction

    function void write(i2cslave_seq_item t);
        if(t.data.size>0) begin
            foreach(t.data[i]) begin
                cg.sample(t,i);
            end
        end
        else begin
            cg.sample(t);
        end
    endfunction
endclass