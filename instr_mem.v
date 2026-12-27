module instr_mem(input [31:0] address,
                 output [31:0] instruction);

  reg [31:0] mem [0:255];           // 256 words

  assign instruction = mem[address[9:2]];

endmodule
