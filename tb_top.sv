`timescale 1ns / 1ps
module tb_top ();

    logic clk;
    logic rst_n;
    logic rx_in;
    logic tx_start;
    logic [7:0] tx_data;
    logic [7:0] rx_data;
    logic rx_done;
    logic tx_out;
    logic tx_busy;

    top uut(
        .clk(clk),
        .rst_n(rst_n),
        .rx_in(rx_in),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .tx_out(tx_out),
        .tx_busy(tx_busy)
    );

    initial begin
        clk = 1'b0;
    end

    always begin
        #5 clk = ~clk;
    end


    assign rx_in = tx_out;

    initial begin

        $dumpfile("tb_top.vcd");
        $dumpvars(0, tb_top);
        
        tx_start = 0;
        tx_data = 8'h00;
        rst_n = 1'b0;
        #40
        rst_n = 1'b1;
        #40
        tx_data = 8'hA5;
        #10
        tx_start = 1'b1;
        #10
        tx_start = 1'b0;

        wait(rx_done == 1'b1);
     #100
      $finish;
      
    end

    



endmodule