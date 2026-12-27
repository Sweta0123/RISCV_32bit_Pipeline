module alu_control(input [6:0] opcode, input [2:0] funct3,
                   input funct7b5, output reg [2:0] op);
  always @(*)
    if (opcode == 7'b1100011)
      op = 3'd1;                       // branch: subtract
    else if (opcode == 7'b0110011 || opcode == 7'b0010011)
      case (funct3)
        3'b000: op = (opcode == 7'b0110011 && funct7b5) ? 3'd1 : 3'd0;
        3'b111: op = 3'd2;             // and
        3'b110: op = 3'd3;             // or
        3'b100: op = 3'd4;             // xor
        default: op = 3'd0;
      endcase
    else
      op = 3'd0;                       // lw, sw: add
endmodule
