module wb_cycle_2(
    input  logic [1:0]  ResultSrcW,
    input  logic [31:0] ALU_ResultW,
    input  logic [31:0] ReadDataW,
    input  logic [31:0] PCMais4W,
    output logic [31:0] ResultW
);

mux3 #(.WIDTH(32)) result_mux (
    .d0(ALU_ResultW),
    .d1(ReadDataW),
    .d2(PCMais4W),
    .s(ResultSrcW),
    .y(ResultW)
);

endmodule