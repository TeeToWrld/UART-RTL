module baud_gen (
    input logic clk,
    input logic rst_n,
    output logic baud_16x_tick
);

 logic [4:0] counter;

always_ff@(posedge clk)
begin 
  if(rst_n == 1'b0)
      begin
        counter <= 0;
      end
      else if(counter == 5'd26)
      begin
        counter <= 0;
      end
      else 
      begin
        counter <= counter + 1;
      end
end
assign baud_16x_tick = (counter == 5'd26) ? 1'b1 : 1'b0;
endmodule


          
    
