module top (
    input logic clk,
    input logic rst_n,
    input logic rx_in,
    input logic tx_start,
    input logic [7:0] tx_data,
    output logic [7:0] rx_data,
    output logic rx_done,
    output logic tx_out,
    output logic tx_busy
);

    logic baud_16x_tick;

  
    baud_gen baud_gen_inst (
        .clk(clk),
        .rst_n(rst_n),
        .baud_16x_tick(baud_16x_tick)
    );

    
    uart_rx uart_rx_inst (
        .clk(clk),
        .baud_16x_tick(baud_16x_tick),
        .rst_n(rst_n),
        .rx_in(rx_in),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );

   
    uart_tx uart_tx_inst (
        .clk(clk),
        .rst_n(rst_n),
        .baud_16x_tick(baud_16x_tick),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_out(tx_out),
        .tx_busy(tx_busy)
    );


endmodule