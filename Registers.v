module registers(input clock, reset, we,
  input [4:0] rs1, rs2, rd,
  input [31:0] wdata,
  output [31:0] rdata1, rdata2);

  reg [31:0] regs[31:0];
  integer i;

  always @(posedge clock)
    if (reset)
      for (i = 0; i < 32; i = i + 1)
        regs[i] <= 0;
    else if (we && rd != 0)
      regs[rd] <= wdata;

  // register 0 always reads as zero
   assign rdata1 = (rs1 == 0) ? 32'b0 : (we && rd == rs1) ? wdata : regs[rs1];
  assign rdata2 = (rs2 == 0) ? 32'b0 : (we && rd == rs2) ? wdata : regs[rs2];

endmodule
