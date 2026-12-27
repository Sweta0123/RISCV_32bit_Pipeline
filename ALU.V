module ALU(
  input [31:0]a,b,
  input [2:0] op,
  output reg [31:0]result
);

always@(*)
  case(op) 
 3'd0:result=a+b;
 3'd1:result=a-b;
 3'd2:result=a&b;
 3'd3: result=a|b;
 3'd4: result=a^b;
 default:result=32'b0;
 endcase
endmodule
