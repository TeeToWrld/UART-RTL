module uart_rx(
    input logic clk,
    input logic baud_16x_tick,
    input logic rst_n,
    input logic rx_in,
    output logic [7:0] rx_data,
    output logic rx_done
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;   
    localparam STOP  = 2'b11;

    logic [1:0] current_state, next_state;

    logic [3:0] tick_count;
    logic [2:0] bit_count;
    logic [7:0] shifter;

    // --- SEQUENTIAL ENGINE ---
    always_ff @(posedge clk)
    begin
        if(!rst_n)
        begin
            tick_count    <= 4'd0;
            current_state <= IDLE;
            bit_count     <= 3'd0;
            shifter       <= 8'd0;
            rx_data       <= 8'd0;
        end
        else 
        begin
            current_state <= next_state;

            // Unified, conflict-free Tick Stopwatch logic
            if(current_state != next_state) begin
                tick_count <= 4'd0;
            end 
            else if(baud_16x_tick) begin
                if(tick_count == 4'd15) begin
                    tick_count <= 4'd0;
                end
                else begin
                    tick_count <= tick_count + 4'd1;   
                end
            end

            // Unified Bit Index and Shifter logic (Both sync'd to dead-center sampling at tick 7)
            if(current_state != DATA) begin
                bit_count <= 3'd0;
            end 
            else if(baud_16x_tick && tick_count == 4'd7) begin
                shifter   <= {rx_in, shifter[7:1]}; // Grab LSB first and push down
                bit_count <= bit_count + 3'd1;      // Increment tracking index smoothly
            end

            // Update output bus when packet validates at the end of the data payload
            if(current_state == STOP && baud_16x_tick && tick_count == 4'd15) begin
                rx_data <= shifter;
            end
        end
    end

    // --- COMBINATIONAL BRAIN ---
    always_comb
    begin
        next_state = current_state;
        rx_done    = 1'b0;

        case(current_state)
            IDLE: begin
                if(!rx_in) begin
                    next_state = START;
                end
            end
            
            START: begin
                if(tick_count == 4'd7 && baud_16x_tick) begin
                    if(!rx_in) begin
                        next_state = DATA;
                    end
                    else begin
                        next_state = IDLE; // False alarm, noise filtered out
                    end
                end
            end
            
            DATA: begin
                // We stay here until the 8th bit (index 7) completes its full 16-tick window cycle
                if(bit_count == 3'd7 && tick_count == 4'd15 && baud_16x_tick) begin
                    next_state = STOP;
                end
            end
            
            STOP: begin
                if(tick_count == 4'd7 && baud_16x_tick) begin
                    if(rx_in) begin // If stop bit is a valid '1'
                        rx_done    = 1'b1;
                        next_state = IDLE;
                    end
                    else begin
                        next_state = IDLE; // Framing error, reset back to IDLE
                    end
                end
            end
            
            default: next_state = IDLE;
        endcase
    end

endmodule