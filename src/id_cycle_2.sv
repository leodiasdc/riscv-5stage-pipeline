module id_cycle_2(
    input  logic        clk,
    input  logic        rst,
    input  logic [4:0]  RDW,
    input  logic [31:0] InstrD,
    input  logic [31:0] PCD,
    input  logic [31:0] PCMais4D,
    input  logic [31:0] ResultW,
    input  logic        RegWriteW,
    input  logic        Stall,
    input  logic        PCSrcE, 
    output logic        RegWriteE,
    output logic        ALUSrcE,
    output logic        MemWriteE,
    output logic [1:0]  ResultSrcE,
    output logic        BranchE,
    output logic [2:0]  ALUControlE,
    output logic [31:0] RD1_E,
    output logic [31:0] RD2_E,
    output logic [31:0] Imm_Ext_E,
    output logic [4:0]  RD_E,
    output logic [31:0] PCE,
    output logic [31:0] PCMais4E,
    output logic [4:0]  RS1_E,
    output logic        JumpE,
    output logic [4:0]  RS2_E,
    output logic [4:0]  RS1_D,
    output logic [4:0]  RS2_D
);

logic [31:0] RD1_D, RD2_D;
logic [31:0] Imm_Ext_D;
logic        RegWriteD, ALUSrcD, MemWriteD, BranchD, JumpD;
logic [2:0]  ALUControlD;
logic [1:0]  ImmSrcD, ResultSrcD;


extend EXT(
    .instr(InstrD[31:7]),
    .immsrc(ImmSrcD),
    .immext(Imm_Ext_D)
);

controller CTRL(
    .op(InstrD[6:0]),
    .funct3(InstrD[14:12]),
    .funct7b5(InstrD[30]),
    .ResultSrc(ResultSrcD),
    .MemWrite(MemWriteD),
    .Jump(JumpD),
    .Branch(BranchD),
    .ALUSrc(ALUSrcD),
    .RegWrite(RegWriteD),
    .ImmSrc(ImmSrcD),
    .ALUControl(ALUControlD)
);

regfile RF(
    .clk(clk),
    .we3(RegWriteW),
    .a1(InstrD[19:15]),
    .a2(InstrD[24:20]),
    .a3(RDW),
    .wd3(ResultW),
    .rd1(RD1_D),
    .rd2(RD2_D)
);

always_ff @(posedge clk) begin
    if (rst) begin
        RegWriteE   <= 1'b0;
        ALUSrcE     <= 1'b0;
        MemWriteE   <= 1'b0;
        ResultSrcE  <= 2'b00;
        BranchE     <= 1'b0;
        ALUControlE <= 3'b000;
        RD1_E       <= 32'b0;
        RD2_E       <= 32'b0;
        Imm_Ext_E   <= 32'b0;
        RD_E        <= 5'b0;
        PCE         <= 32'b0;
        PCMais4E    <= 32'b0;
        RS1_E       <= 5'b0;
        RS2_E       <= 5'b0;
        JumpE       <= 1'b0;
    end else if (Stall || PCSrcE) begin
        RegWriteE   <= 1'b0;
        ALUSrcE     <= 1'b0;
        MemWriteE   <= 1'b0;
        ResultSrcE  <= 2'b00;
        BranchE     <= 1'b0;
        ALUControlE <= 3'b000;
        RD1_E       <= 32'b0;
        RD2_E       <= 32'b0;
        Imm_Ext_E   <= 32'b0;
        RD_E        <= 5'b0;
        PCE         <= PCE;
        PCMais4E    <= PCMais4E;
        RS1_E       <= 5'b0;
        RS2_E       <= 5'b0;
        JumpE       <= 1'b0;
    end else begin
        RegWriteE   <= RegWriteD;
        ALUSrcE     <= ALUSrcD;
        MemWriteE   <= MemWriteD;
        ResultSrcE  <= ResultSrcD;
        BranchE     <= BranchD;
        ALUControlE <= ALUControlD;
        RD1_E       <= RD1_D;
        RD2_E       <= RD2_D;
        Imm_Ext_E   <= Imm_Ext_D;
        RD_E        <= InstrD[11:7];
        PCE         <= PCD;
        PCMais4E    <= PCMais4D;
        RS1_E       <= InstrD[19:15];
        RS2_E       <= InstrD[24:20];
        JumpE       <= JumpD;
    end
end

assign RS1_D = InstrD[19:15];
assign RS2_D = InstrD[24:20];
endmodule