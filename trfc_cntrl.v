module traffic_control(input clk, input rst, input ped_req, output reg [1:0] NS, output reg [1:0] EW);

parameter S0 = 3'd0;    
parameter S1 = 3'd1;    
parameter S2 = 3'd2;    
parameter S3 = 3'd3;    
parameter S4 = 3'd4;    


reg [2:0] state, next_state, resume_next;
reg [3:0] counter;
reg pending_req;


always @(posedge clk or posedge rst) begin
    if (rst) begin
        state   <= S0;
        counter <= 4'd0;
        pending_req <= 0;
        resume_next <= S0;
    end
    else begin
        state <= next_state;
        if (next_state != state)
            counter <= 4'd0;             
        else
            counter <= counter + 1'b1;

        if (ped_req)
            pending_req <= 1'b1;
        else if (next_state == S4)
            pending_req <= 1'b0;

        if (state == S4) begin
            if (ped_req)
                    pending_req <= 1'b1;
            end
        else if (next_state == S4)
            pending_req <= 1'b0;
        else if (ped_req)
            pending_req <= 1'b1;
            end
        end

always @(*) begin
    next_state = state;  
        case (state)
        S0: begin
            if (counter == 4'd9) next_state = S1;
        end   
        S1: begin
            if (counter == 4'd4)begin
                if(ped_req || pending_req) begin
                    next_state = S4;
                end
                else next_state = S2;
            end
        end   
        S2: begin
            if (counter == 4'd4) next_state = S3;
        end
        S3: begin
            if (counter == 4'd9)begin
                if(ped_req || pending_req) begin
                    next_state = S4;
                end
                else next_state = S0;
            end
        end  
        S4:begin
            if(counter == 4'd1)begin
                next_state = resume_next;
            end
        end 
         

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
        S4: begin NS = 2'b10; EW = 2'b10; end
        default: begin NS = 2'b10; EW = 2'b10; end
    endcase
end

endmodule