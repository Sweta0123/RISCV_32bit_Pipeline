module control(input [6:0] opcode,
               output reg reg_write, mem_read, mem_write,
               output reg alu_src, branch, jump);

  always @(*) begin
    // everything off by default
    reg_write = 0; mem_read = 0; mem_write = 0;
    alu_src = 0;   branch = 0;   jump = 0;

    case (opcode)
      7'b0110011: reg_write = 1;                       // R-type
      7'b0010011: begin reg_write = 1; alu_src = 1; end // addi
      7'b0000011: begin reg_write = 1; alu_src = 1;
                        mem_read = 1; end              // lw
      7'b0100011: begin alu_src = 1; mem_write = 1; end // sw
      7'b1100011: branch = 1;                          // beq, bne
      7'b1101111: begin reg_write = 1; jump = 1; end   // jal
      default: ;
    endcase
  end
endmodule
