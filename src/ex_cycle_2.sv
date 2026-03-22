module ex_cycle_2(
    input  logic        clk,
    input  logic        rst,
    input  logic        RegWriteE,
    input  logic        ALUSrcE,
    input  logic        MemWriteE,
    input  logic [1:0]  ResultSrcE,
    input  logic        BranchE,
    input  logic [2:0]  ALUControlE,
    input  logic [31:0] RD1_E,
    input  logic [31:0] RD2_E,
    input  logic [31:0] Imm_Ext_E,
    input  logic [4:0]  RD_E,
    input  logic [31:0] PCE,
    input  logic [31:0] PCMais4E,
    input  logic [31:0] ResultW,
    input  logic [1:0]  ForwardAE,
    input  logic [1:0]  ForwardBE,
    input  logic        JumpE,

    output logic        PCSrcE,
    output logic        RegWriteM,
    output logic        MemWriteM,
    output logic [1:0]  ResultSrcM,
    output logic [4:0]  RD_M,
    output logic [31:0] PCMais4M,
    output logic [31:0] WriteDataM,
    output logic [31:0] ALU_ResultM,
    output logic [31:0] PCTargetE
);


logic [31:0] SrcAE, SrcB, SrcBE;
logic ZeroE;
logic [31:0] ALU_ResultE;

// ok
mux3 #(.WIDTH(32)) MUXA(
    .d0(RD1_E),
    .d1(ResultW),
    .d2(ALU_ResultM),
    .s(ForwardAE),
    .y(SrcAE)
);

// ok
mux3 #(.WIDTH(32)) MUXB(
    .d0(RD2_E),
    .d1(ResultW),
    .d2(ALU_ResultM),
    .s(ForwardBE),
    .y(SrcB)
);

// ok
mux2 #(.WIDTH(32)) ALUSRC(
    .d0(SrcB),
    .d1(Imm_Ext_E),
    .s(ALUSrcE),
    .y(SrcBE)
);

// ok
alu ALU(
    .a(SrcAE),
    .b(SrcBE),
    .alucontrol(ALUControlE),
    .result(ALU_ResultE),
    .zero(ZeroE)
);

// ok
adder BR_ADD(
    .a(PCE),
    .b(Imm_Ext_E),
    .y(PCTargetE)
);

always_comb begin
    PCSrcE = 1'b0;
    if (ZeroE & BranchE | JumpE) begin
        PCSrcE = 1'b1;
    end
end

always_ff @(posedge clk) begin
    if (rst) begin
        RegWriteM  <= 1'b0;
        MemWriteM  <= 1'b0;
        ResultSrcM <= 2'b00;
        RD_M       <= 5'b0;
        PCMais4M   <= 32'b0;
        WriteDataM <= 32'b0;
        ALU_ResultM <= 32'b0;
    end else begin
        RegWriteM  <= RegWriteE;
        MemWriteM  <= MemWriteE; 
        ResultSrcM <= ResultSrcE;
        RD_M       <= RD_E;
        PCMais4M   <= PCMais4E;
        WriteDataM <= SrcB;
        ALU_ResultM <= ALU_ResultE;

    end
end
endmodule