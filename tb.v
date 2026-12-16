

module tb_traffic_control;
    reg clk;
    reg rst;
    wire [1:0] NS;
    wire [1:0] EW;

    traffic_control uut(.clk(clk), .rst(rst), .NS(NS), .EW(EW));

    always 
        #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        #20 rst = 0;

        #500;
        $finish;
    end
    initial begin
        $dumpfile("traffic.vcd");
        $dumpvars(0, tb_traffic_control);
    end

endmodule