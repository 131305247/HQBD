`timescale 1ns / 1ps

module tb_adder_tree;

   // Parâmetros
   parameter IN_DATA_WIDTH = 16;
   parameter IN_DATA_NS = 4;

   // Sinais
   logic clk;
   logic rst_n;
   logic i_valid;
   logic [IN_DATA_WIDTH*IN_DATA_NS-1:0] i_data;
   logic o_valid;
   logic [(IN_DATA_WIDTH+$clog2(IN_DATA_NS))-1:0] o_data;

   // Instanciação do DUT (Device Under Test)
   adder_tree #(
      .IN_DATA_WIDTH(IN_DATA_WIDTH),
      .IN_DATA_NS(IN_DATA_NS)
   ) dut (
      .clk(clk),
      .rst_n(rst_n),
      .i_valid(i_valid),
      .i_data(i_data),
      .o_valid(o_valid),
      .o_data(o_data)
   );

   // Clock (período de 10 ns)
   always #5 clk = ~clk;

   // Sequência de testes
   initial begin
      // Geração do arquivo VCD
      $dumpfile("adder_tree_test.vcd");   // Nome do arquivo VCD gerado
      $dumpvars(0, tb_adder_tree);        // Registrar todas as variáveis do módulo tb_adder_tree

      // Inicialização
      clk = 0;
      rst_n = 0;
      i_valid = 0;
      i_data = 0;

      // Reset
      #10;
      rst_n = 1;

      // Aplicação de dados de entrada
      #10;
      i_data = {16'd5, 16'd10, 16'd15, 16'd20}; // Soma esperada: 5 + 10 + 15 + 20 = 50
      i_valid = 1;

      // Esperar 1 ciclo de clock
      #10;
      i_valid = 0;

      // Aguardar o sinal o_valid
      wait(o_valid == 1);

      // Exibir o resultado
      $display("Soma: %0d", o_data);

      repeat(10) @(posedge clk);
      // Finalizar simulação
      #10;
      $finish;
   end
endmodule