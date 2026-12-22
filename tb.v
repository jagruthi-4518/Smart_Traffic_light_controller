module tb_traffic_control;

    reg clk;
    reg rst;
    reg ped_req;

    wire [1:0] NS;
    wire [1:0] EW;

    wire [2:0] state_w;
    wire [2:0] next_state_w;
    wire [3:0] counter_w;
    wire pending_req_w;
    wire [2:0] resume_next_w;

    assign state_w       = uut.state;
    assign next_state_w  = uut.next_state;
    assign counter_w     = uut.counter;
    assign pending_req_w = uut.pending_req;
    assign resume_next_w = uut.resume_next;

    traffic_control uut(
        .clk(clk),
        .rst(rst),
        .ped_req(ped_req),
        .NS(NS),
        .EW(EW)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Reset task
    task reset_dut;
    begin
        rst = 1;
        ped_req = 0;
        repeat(2) @(posedge clk);
        @(negedge clk);
        rst = 0;
    end
    endtask

    // Pedestrian request pulse
    task request_pulse;
    begin
        @(negedge clk);
        ped_req = 1;
        @(negedge clk);
        ped_req = 0;
    end
    endtask

    initial begin

        clk = 0;
        rst = 0;
        ped_req = 0;

        $dumpfile("traffic.vcd");
        $dumpvars(0, tb_traffic_control);

        $monitor(
    "Time=%0t | State=%0d | Next=%0d | Counter=%0d | PED=%b | Pending=%b | Resume=%0d | NS=%b | EW=%b",
    $time,
    state_w,
    next_state_w,
    counter_w,
    ped_req,
    pending_req_w,
    resume_next_w,
    NS,
    EW
);

        // TEST 1: Normal traffic operation
        $display("\nTEST 1: Normal Traffic");
        reset_dut();
        repeat(45) @(posedge clk);

        // TEST 2: Request during S0
        $display("\nTEST 2: Request during S0");
        reset_dut();
        wait(uut.state == uut.S0);
        request_pulse();
        repeat(40) @(posedge clk);

        // TEST 3: Request during S2
        $display("\nTEST 3: Request during S2");
        reset_dut();
        wait(uut.state == uut.S2);
        request_pulse();
        repeat(40) @(posedge clk);

        // TEST 4: Request during S4
        $display("\nTEST 4: Request during S4");
        reset_dut();
        wait(uut.state == uut.S0);
        request_pulse();
        wait(uut.state == uut.S4);
        request_pulse();
        repeat(60) @(posedge clk);

        // TEST 5: Multiple requests
        $display("\nTEST 5: Multiple Requests");
        reset_dut();
        wait(uut.state == uut.S0);
        request_pulse();
        wait(uut.state == uut.S2);
        request_pulse();
        repeat(60) @(posedge clk);

        $finish;

    end

endmodule