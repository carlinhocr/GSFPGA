module Shift_In_LSB (
  input            i_Clk,
  input            i_Data,
  output reg [7:0] o_Byte       = 8'h00,
  output reg       o_Byte_Valid = 1'b0
);

  reg [7:0] r_Shift = 8'h00;
  reg [2:0] r_Count = 3'd0;   // 0..7; de 7 pasa solo a 0

  always @(posedge i_Clk) begin
    r_Shift      <= {i_Data, r_Shift[7:1]};   // corre a la derecha
    r_Count      <= r_Count + 1'b1;
    o_Byte_Valid <= 1'b0;

    // En este flanco r_Shift tiene solo 7 bits del byte;
    // el octavo es el i_Data que entra ahora mismo.
    if (r_Count == 3'd7) begin
      o_Byte       <= {i_Data, r_Shift[7:1]};
      o_Byte_Valid <= 1'b1;
    end
  end
endmodule


module Shift_Out_LSB (
  input        i_Clk,
  input  [7:0] i_Byte,
  input        i_Load,
  output       o_Data,
  output       o_Active,
  output       o_Ready
);

  reg [7:0] r_Shift  = 8'h00;
  reg [2:0] r_Count  = 3'd0;
  reg       r_Active = 1'b0;

  assign o_Ready  = !r_Active || (r_Count == 3'd7);
  assign o_Data   = r_Shift[0];
  assign o_Active = r_Active;

  always @(posedge i_Clk) begin
    if (i_Load && o_Ready) begin
      r_Shift  <= i_Byte;               // bit 0 sale ya en o_Data
      r_Count  <= 3'd0;
      r_Active <= 1'b1;
    end else if (r_Active) begin
      r_Shift <= {1'b0, r_Shift[7:1]};  // corre a la derecha, entra 0
      r_Count <= r_Count + 1'b1;
      if (r_Count == 3'd7)
        r_Active <= 1'b0;               // ya salió el bit 7
    end
  end

endmodule


module Shift_In_MSB (
  input            i_Clk,
  input            i_Data,
  output reg [7:0] o_Byte       = 0,
  output reg       o_Byte_Valid = 0
);
  reg [7:0] r_Shift = 0;
  reg [2:0] r_Count = 0;   // 0..7, al pasar de 7 vuelve solo a 0

  //it is MSB 

  always @(posedge i_Clk) begin
    r_Shift[0]   <= i_Data
    r_Shift[7:1] <= r_Shift[6:0]
    r_Count      <= r_Count + 1;
    o_Byte_Valid <= 1'b0;

    if (r_Count == 3'd7) begin
      o_Byte       <= {r_Shift[6:0], i_Data};  // ojo: no r_Shift
      o_Byte_Valid <= 1'b1;                    // pulso de 1 clock: "hay byte nuevo"
    end
    //outside we have something that reads the byte from o_Byte

  end
endmodule



module Shift_Out_MSB (
  input        i_Clk,
  input  [7:0] i_Byte,
  input        i_Load,
  output       o_Data,
  output       o_Active,
  output       o_Ready
);

  reg [7:0] r_Shift  = 8'h00;
  reg [2:0] r_Count  = 3'd0;
  reg       r_Active = 1'b0;

  assign o_Ready  = !r_Active || (r_Count == 3'd7);
  assign o_Data   = r_Shift[7];
  assign o_Active = r_Active;

  always @(posedge i_Clk) begin
    if (i_Load && o_Ready) begin
      r_Shift  <= i_Byte;               // bit 7 sale ya en o_Data
      r_Count  <= 3'd0;
      r_Active <= 1'b1;
    end else if (r_Active) begin
      r_Shift <= {r_Shift[6:0], 1'b0};  // corre a la izquierda, entra 0
      r_Count <= r_Count + 1'b1;
      if (r_Count == 3'd7)
        r_Active <= 1'b0;               // ya salió el bit 0
    end
  end
endmodule

/*
Cómo se usa:

Ponés el byte en i_Byte y das un pulso de 1 clock en i_Load cuando o_Ready = 1. 
En los 8 flancos siguientes o_Data saca los bits 7…0, MSB primero, igual que lo espera Shift_In.
o_Ready también vale 1 durante el último bit. 
Si cargás el byte siguiente en ese momento, sale sin perder un clock.
o_Active marca los clocks en que o_Data tiene un bit válido. 
Es justo la señal de "acá empieza el byte" que le falta a Shift_In. 
Si le agregás una entrada i_Active y hacés que solo desplace y cuente cuando vale 1, 
los dos módulos quedan sincronizados solos. En SPI esa señal se llama chip select.

i_Load   _/‾\________________
o_Active ___/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\_
o_Data   ____________________   ← 0x00:

*/

/*
command to compile and run:

yosys -p "synth_ice40 -top Delay -json c6_p3_delay.json" c6_p3_delay.v
nextpnr-ice40 --hx1k --package vq100 --pcf c6_p3_delay.pcf --json c6_p3_delay.json --asc c6_p3_delay.asc
icepack c6_p3_delay.asc c6_p3_delay.bin
iceprog c6_p3_delay.bin


command to install the suite (x64 for intel, darwin for arm)
download from https://github.com/YosysHQ/oss-cad-suite-build/releases

xattr -d com.apple.quarantine oss-cad-suite-darwin-*.tgz
tar xzf oss-cad-suite-darwin-*.tgz
source oss-cad-suite/environment
*/