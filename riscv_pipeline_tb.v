module tb;
  reg clock = 0, reset = 1;
  integer i;
  riscv_pipeline dut(.clock(clock), .reset(reset));
  always #5 clock = ~clock;

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
    for (i = 0; i < 256; i = i + 1) dut.imem.mem[i] = 32'h00000013;  // NOP
    dut.imem.mem[0] = 32'h01400093;  // addi x1, x0, 20
    dut.imem.mem[1] = 32'h00600113;  // addi x2, x0, 6
    dut.imem.mem[2] = 32'h002081B3;  // add  x3, x1, x2   (forwarding)
    dut.imem.mem[3] = 32'h40208233;  // sub  x4, x1, x2
    dut.imem.mem[4] = 32'h00302423;  // sw   x3, 8(x0)
    dut.imem.mem[5] = 32'h00802283;  // lw   x5, 8(x0)
    dut.imem.mem[6] = 32'h005283B3;  // add  x7, x5, x5   (stall)
    dut.imem.mem[7] = 32'h00518463;  // beq  x3, x5, +8   (taken)
    dut.imem.mem[8] = 32'h00100313;  // addi x6, x0, 1    (skipped)
    dut.imem.mem[9] = 32'h0000006F;  // jal  x0, 0        (stop)
    #12 reset = 0;
    #300;
    $display("x3=%0d x4=%0d x5=%0d x6=%0d x7=%0d",
      dut.rf.regs[3], dut.rf.regs[4], dut.rf.regs[5], dut.rf.regs[6], dut.rf.regs[7]);
    $finish;
  end
endmodule
