module mem_cycle_2(
    input  logic        clk,
    input  logic        rst,
    input  logic        RegWriteM,
    input  logic        MemWriteM,
    input  logic [1:0]  ResultSrcM,
    input  logic [4:0]  RD_M,
    input  logic [31:0] PCMais4M,
    input  logic [31:0] WriteDataM,
    input  logic [31:0] ALU_ResultM,

    output logic        RegWriteW,
    output logic [1:0]  ResultSrcW,
    output logic [4:0]  RD_W,
    output logic [31:0] PCMais4W,
    output logic [31:0] ALU_ResultW,
    output logic [31:0] ReadDataW
);

logic [31:0] ReadDataM;

dmem DMEM(
    .clk(clk),
    .a(ALU_ResultM),
    .wd(WriteDataM),
    .we(MemWriteM),
    .rd(ReadDataM)
);

always_ff @(posedge clk) begin
    if (rst) begin
        RegWriteW   <= 1'b0;
        ResultSrcW  <= 2'b00;
        RD_W        <= 5'b0;
        PCMais4W    <= 32'b0;
        ALU_ResultW <= 32'b0;
        ReadDataW   <= 32'b0;
    end else begin
        RegWriteW   <= RegWriteM;
        ResultSrcW  <= ResultSrcM;
        RD_W        <= RD_M;
        PCMais4W    <= PCMais4M;
        ALU_ResultW <= ALU_ResultM;
        ReadDataW   <= ReadDataM;
    end
end

endmodule