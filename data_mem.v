
module data_mem(input clock, mem_write,
                input [31:0] address, wdata,
                output [31:0] rdata);

  reg [31:0] mem [0:255];

  assign rdata = mem[address[9:2]]; // read: no clock

  always @(posedge clock)           // write: on rising edge
    if (mem_write)
      mem[address[9:2]] <= wdata;

endmodule
