import i2cslave_pkg::*;
import sva_delay_repeat_range_pkg::*;
interface i2c_checkers( input bit clk,
                        input logic rst,
                        input tri1 sda,
                        input tri1 scl,                   
                        input logic sda_c,
                        input logic scl_c);

    int clk_edge_t_hd_sta;      
    int clk_edge_scl_low_period; 
    int clk_edge_scl_high_period;
    int clk_edge_t_su_sta;       
    int clk_edge_t_hd_dat;       
    int clk_edge_t_su_dat;       
    int clk_edge_t_su_sto;       
    int clk_edge_t_buff;

    function set_config(i2cslave_agent_config cfg);
        clk_edge_t_hd_sta           = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(T_HD_STA/1ps));
        clk_edge_scl_low_period     = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(SCL_LOW_PERIOD/1ps));
        clk_edge_scl_high_period    = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(SCL_HIGH_PERIOD/1ps));
        clk_edge_t_su_sta           = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(T_SU_STA/1ps));
        clk_edge_t_hd_dat           = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(T_HD_DAT/1ps));
        clk_edge_t_su_dat           = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(T_SU_DAT/1ps));
        clk_edge_t_su_sto           = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(T_SU_STO/1ps));
        clk_edge_t_buff             = cfg.calculate_num_of_clock_edge_from_time(.time_in_ps(T_BUFF/1ps));
    endfunction        

    //sequence for start_sequence
    sequence start_condition_s;
       $stable(sda) throughout (##[dynamic_delay(clk_edge_t_hd_sta):$] !scl);
    endsequence

    property start_condition_p;
        @(posedge clk) $fell(sda) |-> start_condition_s;
    endproperty

    start_condition_a : assert property(start_condition_p) $info("incr4_addr_change passed"); else $error("start_condition_p failed");

endinterface