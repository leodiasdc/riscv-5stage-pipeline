module if_cycle_2(
    input  logic        clk,
    input  logic        rst,
    input  logic        Stall,
    input  logic        PCSrcE,
    input  logic [31:0] PCTargetE,

    output logic [31:0] InstrD,
    output logic [31:0] PCD,
    output logic [31:0] PCMais4D
);

logic [31:0] PCF;
logic [31:0] PCF_linha;
logic [31:0] PCMais4F;
logic [31:0] InstrF;

mux2 #(.WIDTH(32)) PC_MUX (
    .d0(PCMais4F),
    .d1(PCTargetE),
    .s (PCSrcE),
    .y (PCF_linha)
);

adder PC_ADDER (
    .a(PCF),
    .b(32'd4),
    .y(PCMais4F)
);

imem IMEM (
    .a (PCF),
    .rd(InstrF)
);

always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        PCF       <= 32'b0;
        InstrD    <= 32'b0;
        PCD       <= 32'b0;
        PCMais4D  <= 32'b0;
    end else if (Stall) begin
        PCF       <= PCF;
        InstrD    <= InstrD;
        PCD       <= PCD;
        PCMais4D  <= PCMais4D;
    end else if (PCSrcE) begin
        PCF       <= PCF_linha;
        InstrD    <= 32'b0;
        PCD       <= PCF;
        PCMais4D  <= PCMais4F;
    end else begin
        PCF       <= PCF_linha;
        InstrD    <= InstrF;
        PCD       <= PCF;
        PCMais4D  <= PCMais4F;
    end
end

endmodule