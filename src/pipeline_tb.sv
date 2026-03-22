module pipeline_tb;

  logic clk;
  logic reset;

  pipeline_top dut (
    .clk(clk),
    .rst(reset)
  );

  // Sinais para monitorar escrita na memória
  logic [31:0] mem_write_address;
  logic [31:0] mem_write_data;
  logic        mem_write_enable;
  
  // Conectar aos sinais do pipeline
  assign mem_write_address = dut.MEM.DMEM.a;
  assign mem_write_data = dut.MEM.DMEM.wd;
  assign mem_write_enable = dut.MEM.DMEM.we;

  initial begin
    reset = 1'b1;
    #22;
    reset = 1'b0;
  end

  always begin
    clk = 1'b1; #5;
    clk = 1'b0; #5;
  end

  initial begin
    $display("time | PC_IF   | Instr_IF | PC_ID   | Instr_ID | ALU_EX  | Br | PCSrc | RD_W | WB | MEM_Write");
  end

  always @(posedge clk) begin
    $display("%4t | %08h | %08h | %08h | %08h | %08h | %1b  | %1b     | %2d   | %08h | %s",
      $time,

      // IF
      dut.IF.PCD,
      dut.IF.InstrF,

      // ID
      dut.ID.PCE,                    // PC do estágio ID/EX
      dut.ID.InstrD,                         // Instr_ID não disponível

      // EX
      dut.EX.ALU_ResultM,
      dut.EX.BranchE,
      dut.EX.PCSrcE,

      // WB
      dut.MEM.RD_W,
      dut.WB.ResultW,
      
      // MEM Write status
      (mem_write_enable) ? $sformatf("W@%h=%h", mem_write_address, mem_write_data) : "--------"
    );
  end

  // Monitor específico para escrita no endereço 100
  always @(posedge clk) begin
    if (mem_write_enable && mem_write_address === 32'h64) begin // 100 decimal = 0x64
      $display("\n=== SUCESSO PARCIAL ===");
      $display("Tempo %0t: Escrita no endereço 100 (0x64)", $time);
      $display("Dado escrito: %0d (0x%h)", mem_write_data, mem_write_data);
      
      if (mem_write_data === 32'h19) begin // 25 decimal = 0x19
        $display("\n========================================");
        $display("SIMULAÇÃO BEM-SUCEDIDA!");
        $display("Valor 25 (0x19) escrito no endereço 100 (0x64)");
        $display("Tempo: %0t", $time);
        $display("========================================\n");
        #10;
        $finish;
      end
    end
  end

  // Monitor adicional para ver todo acesso à memória
  always @(posedge clk) begin
    if (mem_write_enable) begin
      $display("[MEM_WRITE] Time=%0t Addr=%h Data=%h Instr@PC=%h", 
               $time, mem_write_address, mem_write_data, dut.IF.PCD);
    end
  end

  // Timeout e verificação final
  initial begin
    #5000; // Aumentei o timeout
    
    $display("\n========================================");
    $display("SIMULAÇÃO TERMINADA (timeout)");
    $display("Tempo final: %0t", $time);
    
    // Verificar estado final da memória
    $display("\nEstado final da DMEM (endereços relevantes):");
    for (int i = 0; i < 10; i++) begin
      $display("DMEM[%0d] = %h", i*4, dut.MEM.DMEM.RAM[i]);
    end
    
    // Verificar especificamente endereço 100
    if (dut.MEM.DMEM.RAM[25] === 32'h19) begin // 100/4 = 25
      $display("\nSUCESSO: Valor 25 encontrado no endereço 100!");
    end else begin
      $display("\nFALHA: Valor no endereço 100 = %h", dut.MEM.DMEM.RAM[25]);
    end
    
    $display("========================================\n");
    $finish;
  end

endmodule