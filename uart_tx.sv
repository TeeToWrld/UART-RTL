module uart_tx (
    input logic clk,
    input logic rst_n,
    input logic baud_16x_tick,
    input logic tx_start,
    input logic [7:0] tx_data,
    output logic tx_out,
    output logic tx_busy
);
    localparam IDLE = 2'b00;
    localparam START = 2'b01;
    localparam DATA = 2'b10;
    localparam STOP = 2'b11;

   logic [1:0] current_state, next_state;

    logic [3:0] tick_count;
    logic [2:0] bit_count;
    logic [7:0] data_reg;

    always_ff @(posedge clk) 
    begin
        if(!rst_n)
        begin 
            current_state <= IDLE;
            data_reg <= 8'd0;
            tick_count <= 4'd0;
            bit_count <= 3'd0;
        end
        else
        begin
            current_state <= next_state;

            if(current_state == IDLE && tx_start)
            begin
            data_reg <= tx_data;
            end

            if(current_state != next_state)
            begin
            tick_count <= 4'd0;
            end
            else if(baud_16x_tick)
        
            begin
                if (tick_count == 4'd15)
                begin
                    tick_count <= 4'd0;
                end
                else
                begin
                tick_count <= tick_count + 1;
                end
            end
            if(current_state != DATA)
            begin
                bit_count <= 3'd0;
            end
            else if(baud_16x_tick && tick_count == 4'd15)
            begin
                bit_count <= bit_count + 1;
            end 



        end
    end
    always_comb
    begin

        tx_busy = 1'b0;
        tx_out = 1'b1;

        next_state = current_state;
        case(current_state)
            IDLE:
            begin
                    tx_busy = 1'b0;
                    tx_out = 1'b1; 
                if(tx_start)
                begin
                    next_state = START;
                end
            end
            START:
            begin
                   tx_busy = 1'b1;
                    tx_out = 0; 
                if(tick_count == 4'd15)
                begin
                    next_state = DATA;
                end
            end
            DATA:
            begin
                    tx_busy = 1'b1;
                    tx_out = data_reg[bit_count]; 
                if(tick_count == 4'd15 && bit_count == 3'd7)
                begin
                    next_state = STOP;
                end
            end
            STOP:
            begin
                    tx_busy = 1'b1;
                    tx_out = 1'b1; 
                if(tick_count == 4'd15)
                begin
                    next_state = IDLE;
                end
            end
        endcase

    end
endmodule