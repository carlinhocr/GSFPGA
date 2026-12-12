module Mux_4_to_1 (
  input i_Data0,
  input i_Data1,
  input i_Data2,
  input i_Data3,
  input i_Sel0,
  input i_Sel1,
  output o_Data
);

  assign o_Data = !i_Sel1 & !i_Sel0 ? i_Data0 : //not i_Sel1 quiere decir que sea False o cero
                  !i_Sel1 & i_Sel0 ? i_Data1 : 
                  i_Sel1 & !i_Sel0 ? i_Data2 : i_Data3 ;
 
  assign o_LED_1 = o_Data;
endmodule


/*
command to compile and run:

yosys -p "synth_ice40 -top Mux_4_to_1 -json c6_p1_mux.json" c6_p1_mux.v
nextpnr-ice40 --hx1k --package vq100 --pcf c6_p1_mux.pcf --json c6_p1_mux.json --asc c6_p1_mux.asc
icepack c6_p1_mux.asc c6_p1_mux.bin
iceprog c6_p1_mux.bin


command to install the suite (x64 for intel, darwin for arm)
download from https://github.com/YosysHQ/oss-cad-suite-build/releases

xattr -d com.apple.quarantine oss-cad-suite-darwin-*.tgz
tar xzf oss-cad-suite-darwin-*.tgz
source oss-cad-suite/environment
*/