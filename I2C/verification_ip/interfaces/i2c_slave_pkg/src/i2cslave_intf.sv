// import i2cslave_pkg::*;
interface i2cslave_intf(input bit clk);
    
    logic rst;
    tri1 sda;
    tri1 scl;                   
    logic sda_c;
    logic scl_c;

    assign (strong0, highz1) sda = sda_c;
    assign (strong0, highz1) scl = scl_c;


    // i2c_checkers i2c_checkers_ins(.clk(clk),
    //                                 .sda(sda),
    //                                 .scl(scl),
    //                                 .sda_c(sda_c),
    //                                 .scl_c(scl_c));
    // function set_config(i2cslave_agent_config cfg);
    //     i2c_checkers_ins.set_config(cfg);
    // endfunction


endinterface