module Demux_1_to_4 (
  input i_Data,
  input i_Sel0,
  input i_Sel1,
  output o_Data0,
  output o_Data1,
  output o_Data2,
  output o_Data3
);

  assign o_Data0 <= !i_Sel1 & !i_Sel0 ? i_Data0 : 1'b0;
  assign o_Data1 <= i_Sel1  & !i_Sel0  ? i_Data1 : 1'b0;
  assign o_Data2 <= !i_Sel1 & i_Sel0  ? i_Data2 : 1'b0;
  assign o_Data3 <= i_Sel1  & i_Sel0   ? i_Data3 : 1'b0;    

endmodule


/*
command to compile and run:

yosys -p "synth_ice40 -top Demux_1_to_4 -json c6_p2_demux.json" c6_p2_demux.v
nextpnr-ice40 --hx1k --package vq100 --pcf c6_p2_demux.pcf --json c6_p2_demux.json --asc c6_p2_demux.asc
icepack c6_p2_demux.asc c6_p2_demux.bin
iceprog c6_p2_demux.bin


command to install the suite (x64 for intel, darwin for arm)
download from https://github.com/YosysHQ/oss-cad-suite-build/releases

xattr -d com.apple.quarantine oss-cad-suite-darwin-*.tgz
tar xzf oss-cad-suite-darwin-*.tgz
source oss-cad-suite/environment
*/