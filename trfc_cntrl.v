module traffic_control(input clk, input rst, input ped_req, output reg [1:0] NS, output reg [1:0] EW);

parameter S0 = 3'd0;    
parameter S0 = 3'd1;    
parameter S0 = 3'd2;    
parameter S0 = 3'd3;    
parameter S0 = 3'd4;    


reg [2:0] state, next_state;
reg [3:0] counter;


always @(posedge clk or posedge rst) begin
    if (rst) begin
        state   <= S0;
        counter <= 4'd0;
    end
    else begin
        state <= next_state;
        if (next_state != state)
            counter <= 4'd0;             
        else
            counter <= counter + 1'b1;
    end
end

always @(*) begin
    next_state = state;                  
    case (state)
        S0: if (counter == 4'd9) next_state = S1;   
        S1: if (counter == 4'd2) next_state = S2;   
        S2: if (counter == 4'd9) next_state = S3;   
        S3: if (counter == 4'd2) next_state = S0; 
        default: next_state = S0;
    endcase
end


always @(*) begin
    NS = 2'b10;
    EW = 2'b10;
    case (state)
        S0: begin NS = 2'b00; EW = 2'b10; end
        S1: begin NS = 2'b01; EW = 2'b10; end
        S2: begin NS = 2'b10; EW = 2'b00; end
        S3: begin NS = 2'b10; EW = 2'b01; end
        default: begin NS = 2'b10; EW = 2'b10; end
    endcase
end

endmodule