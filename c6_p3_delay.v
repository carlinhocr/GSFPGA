module Delay (
  input i_Data_to_Delay,
  input i_Clk
);

  reg [3:0] r_Shift;
  always @(posedge i_Clk) begin
    r_Shift[0] <= i_Data_to_Delay;
    r_Shift[3:1] <= r_Shift[2:0]; //rotate the values of the shift register
    //as all assigments happen simulatneously the new 0 is data to delay and the old zero is pos 1
  end
  
endmodule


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