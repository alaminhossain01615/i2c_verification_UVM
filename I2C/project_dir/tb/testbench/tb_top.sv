import defines_pkg::*;
import uvm_pkg::*;
import i2cslave_tests_pkg::*;

module tb_top;
    //Clock generation. By default clock frequency is 48MHz
    bit clk;
    initial forever begin
        clk = ~clk;
        #(1e9 / (2 * `FREQ));
    end

    i2cslave_intf i2cslave_bus(.clk(clk));

    //DUT connection
    i2cSlaveTop dut(.clk(i2cslave_bus.clk),
                    .rst(i2cslave_bus.rst),
                    .sda(i2cslave_bus.sda),
                    .scl(i2cslave_bus.scl));

    initial begin
        uvm_config_db #(virtual i2cslave_intf) :: set(null, "*", "i2cslave_bus", i2cslave_bus);
        run_test();
    end


endmodule