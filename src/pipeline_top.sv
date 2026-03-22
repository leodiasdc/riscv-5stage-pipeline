module pipeline_top(
    input  logic clk,
    input  logic rst
);

logic        PCSrcE;
logic [31:0] PCTargetE;

logic [31:0] InstrD;
logic [31:0] PCD;
logic [31:0] PCMais4D;

logic        RegWriteE;
logic        ALUSrcE;
logic        MemWriteE;
logic [1:0]  ResultSrcE;
logic        BranchE;
logic        JumpE;
logic [2:0]  ALUControlE;
logic [31:0] RD1_E;
logic [31:0] RD2_E;
logic [31:0] Imm_Ext_E;
logic [4:0]  RD_E;
logic [31:0] PCE;
logic [31:0] PCMais4E;
logic [4:0]  RS1_E;
logic [4:0]  RS2_E;
logic [4:0]  RS1_D;
logic [4:0]  RS2_D;

logic        RegWriteM;
logic        MemWriteM;
logic [1:0]  ResultSrcM;
logic [4:0]  RD_M;
logic [31:0] PCMais4M;
logic [31:0] WriteDataM;
logic [31:0] ALU_ResultM;

logic        RegWriteW;
logic [1:0]  ResultSrcW;
logic [4:0]  RD_W;
logic [31:0] PCMais4W;
logic [31:0] ALU_ResultW;
logic [31:0] ReadDataW;
logic [31:0] ResultW;

logic [1:0] ForwardAE;
logic [1:0] ForwardBE;

logic       Stall;

if_cycle_2 IF (
    .clk(clk),
    .rst(rst),
    .Stall(Stall),
    .PCSrcE(PCSrcE),
    .PCTargetE(PCTargetE),
    .InstrD(InstrD),
    .PCD(PCD),
    .PCMais4D(PCMais4D)
);

id_cycle_2 ID (
    .clk(clk),
    .rst(rst),
    .RDW(RD_W),
    .Stall(Stall),
    .InstrD(InstrD),
    .PCD(PCD),
    .PCMais4D(PCMais4D),
    .ResultW(ResultW),
	.RegWriteW(RegWriteW),
    .RegWriteE(RegWriteE),
    .ALUSrcE(ALUSrcE),
    .MemWriteE(MemWriteE),
    .ResultSrcE(ResultSrcE),
    .BranchE(BranchE),
    .JumpE(JumpE),
    .PCSrcE(PCSrcE),
    .ALUControlE(ALUControlE),
    .RD1_E(RD1_E),
    .RD2_E(RD2_E),
    .Imm_Ext_E(Imm_Ext_E),
    .RD_E(RD_E),
    .PCE(PCE),
    .PCMais4E(PCMais4E),
    .RS1_E(RS1_E),
    .RS2_E(RS2_E),
    .RS1_D(RS1_D),
    .RS2_D(RS2_D)
);

hazard_unit HU (
    .rst(rst),
    .RegWriteM(RegWriteM),
    .RegWriteW(RegWriteW),
    .RD_M(RD_M),
    .ResultSrc(ResultSrcE),
    .RD_W(RD_W),
    .RD_E(RD_E),
    .Rs1_D(RS1_D),
    .Rs2_D(RS2_D),
    .Rs1_E(RS1_E),
    .Rs2_E(RS2_E),
    .ForwardAE(ForwardAE),
    .ForwardBE(ForwardBE),
    .Stall(Stall)
);

ex_cycle_2 EX (
    .clk(clk),
	.rst(rst),
    .RegWriteE(RegWriteE),
    .ALUSrcE(ALUSrcE),
    .MemWriteE(MemWriteE),
    .ResultSrcE(ResultSrcE),
    .BranchE(BranchE),
    .JumpE(JumpE),
    .ALUControlE(ALUControlE),
    .RD1_E(RD1_E),
    .RD2_E(RD2_E),
    .Imm_Ext_E(Imm_Ext_E),
    .RD_E(RD_E),
    .PCE(PCE),
    .PCMais4E(PCMais4E),
    .ResultW(ResultW),
    .ForwardAE(ForwardAE),
    .ForwardBE(ForwardBE),
    .PCSrcE(PCSrcE),
    .RegWriteM(RegWriteM),
    .MemWriteM(MemWriteM),
    .ResultSrcM(ResultSrcM),
    .RD_M(RD_M),
    .PCMais4M(PCMais4M),
    .WriteDataM(WriteDataM),
    .ALU_ResultM(ALU_ResultM),
    .PCTargetE(PCTargetE)
);

mem_cycle_2 MEM (
    .clk(clk),
    .rst(rst),
    .RegWriteM(RegWriteM),
    .MemWriteM(MemWriteM),
    .ResultSrcM(ResultSrcM),
    .RD_M(RD_M),
    .PCMais4M(PCMais4M),
    .WriteDataM(WriteDataM),
    .ALU_ResultM(ALU_ResultM),
    .RegWriteW(RegWriteW),
    .ResultSrcW(ResultSrcW),
    .RD_W(RD_W),
    .PCMais4W(PCMais4W),
    .ALU_ResultW(ALU_ResultW),
    .ReadDataW(ReadDataW)
);

wb_cycle_2 WB (
	.PCMais4W(PCMais4W),
    .ResultSrcW(ResultSrcW),
    .ALU_ResultW(ALU_ResultW),
    .ReadDataW(ReadDataW),
    .ResultW(ResultW)
);

endmodule
