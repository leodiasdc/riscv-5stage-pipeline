module hazard_unit(
    input  logic        rst,
    input  logic        RegWriteM,
    input  logic        RegWriteW,
    input  logic [4:0]  RD_M,
    input  logic [4:0]  RD_W,
    input  logic [4:0]  RD_E,
    input  logic [4:0]  Rs1_D,
    input  logic [4:0]  Rs2_D,
    input  logic [4:0]  Rs1_E,
    input  logic [1:0]  ResultSrc,
    input  logic [4:0]  Rs2_E,
    output logic [1:0]  ForwardAE,
    output logic [1:0]  ForwardBE,
    output logic        Stall,
    output logic        StallBranch
);

assign ForwardAE =
    rst ? 2'b00 :
    (RegWriteM && RD_M != 0 && RD_M == Rs1_E) ? 2'b10 :
    (RegWriteW && RD_W != 0 && RD_W == Rs1_E) ? 2'b01 : 2'b00;

assign ForwardBE =
    rst ? 2'b00 :
    (RegWriteM && RD_M != 0 && RD_M == Rs2_E) ? 2'b10 :
    (RegWriteW && RD_W != 0 && RD_W == Rs2_E) ? 2'b01 : 2'b00;

// Load-use hazard detection
// we need to check if the instruction in EX is a load instruction
// and if the destination register of that load matches the source registers of the instruction in ID
assign Stall = ResultSrc == 2'b01 && (
    (RD_E != 0 && (RD_E == Rs1_D || RD_E == Rs2_D))
);

endmodule

/*

IF -> ?????
ID -> addi x2, x3, 14
EX -> lw x3, 0(x4)

Acima, temos um hazard de dados, pois a instrução de ID depende do resultado da instrução de EX.

Para resolver esse hazard, precisamos inserir um stall (bolha) no pipeline, o que significa que a instrução de ID não deve avançar para a próxima etapa até que o dado necessário esteja disponível.
No próximo clock então temos
IF -> ??????
ID -> addi x2, x3, 14
EX -> bubble
MEM -> lw x3, 0(x4)
*/