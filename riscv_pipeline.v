module riscv_pipeline(input clock, reset);
  // ---------- declarations ----------
  reg  [31:0] pc;
  wire [31:0] instr;

  reg  [31:0] ifid_pc, ifid_instr;

  wire reg_write, mem_read, mem_write, alu_src, branch, jump;
  wire [31:0] rdata1, rdata2, imm;

  reg idex_reg_write, idex_mem_read, idex_mem_write, idex_alu_src, idex_branch, idex_jump;
  reg [31:0] idex_pc, idex_instr, idex_rdata1, idex_rdata2, idex_imm;

  reg exmem_reg_write, exmem_mem_read, exmem_mem_write;
  reg [31:0] exmem_result, exmem_store;
  reg [4:0]  exmem_rd;

  reg memwb_reg_write;
  reg [31:0] memwb_wdata;
  reg [4:0]  memwb_rd;

  wire [2:0]  op;
  wire [31:0] src_a, src_b, result, load_data, target;
  wire stall, take;

  // ---------- IF ----------
  instr_mem imem(.address(pc), .instruction(instr));

  always @(posedge clock)
    if (reset)       pc <= 0;
    else if (take)   pc <= target;
    else if (!stall) pc <= pc + 4;

  // IF/ID register
  always @(posedge clock)
    if (reset || take) begin
      ifid_pc <= 0;
      ifid_instr <= 32'h00000013;   // NOP
    end else if (!stall) begin
      ifid_pc <= pc;
      ifid_instr <= instr;
    end

  // ---------- ID ----------
  control cu(.opcode(ifid_instr[6:0]), .reg_write(reg_write), .mem_read(mem_read),
    .mem_write(mem_write), .alu_src(alu_src), .branch(branch), .jump(jump));

  registers rf(.clock(clock), .reset(reset), .we(memwb_reg_write),
    .rs1(ifid_instr[19:15]), .rs2(ifid_instr[24:20]), .rd(memwb_rd),
    .wdata(memwb_wdata), .rdata1(rdata1), .rdata2(rdata2));

  imm_gen ig(.instr(ifid_instr), .imm(imm));

  // stall: the instruction ahead is lw and we need its result
  assign stall = idex_mem_read && idex_instr[11:7] != 0 &&
                 (idex_instr[11:7] == ifid_instr[19:15] ||
                  idex_instr[11:7] == ifid_instr[24:20]);

  // ID/EX register
  always @(posedge clock) begin
    if (reset || take || stall) begin      // insert a bubble
      idex_reg_write <= 0; idex_mem_read <= 0; idex_mem_write <= 0;
      idex_branch <= 0;    idex_jump <= 0;
    end else begin
      idex_reg_write <= reg_write; idex_mem_read <= mem_read;
      idex_mem_write <= mem_write; idex_branch <= branch;
      idex_jump <= jump;
    end
    idex_alu_src <= alu_src;
    idex_pc <= ifid_pc;     idex_instr <= ifid_instr;
    idex_rdata1 <= rdata1;  idex_rdata2 <= rdata2;
    idex_imm <= imm;
  end

  // ---------- EX ----------
  // forwarding: use the newest value of each source register
  assign src_a =
    (exmem_reg_write && exmem_rd != 0 && exmem_rd == idex_instr[19:15]) ? exmem_result :
    (memwb_reg_write && memwb_rd != 0 && memwb_rd == idex_instr[19:15]) ? memwb_wdata :
    idex_rdata1;
  assign src_b =
    (exmem_reg_write && exmem_rd != 0 && exmem_rd == idex_instr[24:20]) ? exmem_result :
    (memwb_reg_write && memwb_rd != 0 && memwb_rd == idex_instr[24:20]) ? memwb_wdata :
    idex_rdata2;

  alu_control ac(.opcode(idex_instr[6:0]), .funct3(idex_instr[14:12]),
    .funct7b5(idex_instr[30]), .op(op));

  ALU alu(.a(src_a), .b(idex_alu_src ? idex_imm : src_b), .op(op), .result(result));

  assign take   = idex_jump || (idex_branch && ((result == 0) ^ idex_instr[12]));
  assign target = idex_pc + idex_imm;

  // EX/MEM register
  always @(posedge clock) begin
    if (reset) begin
      exmem_reg_write <= 0; exmem_mem_read <= 0; exmem_mem_write <= 0;
    end else begin
      exmem_reg_write <= idex_reg_write;
      exmem_mem_read  <= idex_mem_read;
      exmem_mem_write <= idex_mem_write;
    end
    exmem_result <= idex_jump ? idex_pc + 4 : result;
    exmem_store  <= src_b;
    exmem_rd     <= idex_instr[11:7];
  end

  // ---------- MEM ----------
  data_mem dmem(.clock(clock), .mem_write(exmem_mem_write),
    .address(exmem_result), .wdata(exmem_store), .rdata(load_data));

  // MEM/WB register (the result is chosen here, then written back)
  always @(posedge clock) begin
    memwb_reg_write <= reset ? 1'b0 : exmem_reg_write;
    memwb_wdata     <= exmem_mem_read ? load_data : exmem_result;
    memwb_rd        <= exmem_rd;
  end
endmodule
