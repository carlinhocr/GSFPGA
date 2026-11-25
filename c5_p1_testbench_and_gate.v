//testbench for and gate exercise c3_p1_and_gate

module And_Gate_TB(); //no inputs or outputs declared

    reg r_In1, r_In2;
    wire w_Out;

    And_Gate UUT //instantiate an UUT with the name of the Verilog Module
    //we connect the inputs and outputs of the testbench to the verilog module
         




endmodule

/*
command to compile and run:

yosys -p "synth_ice40 -top Reset_Async -json c4_p7_reset_async.json" c4_p7_reset_async.v
nextpnr-ice40 --hx1k --package vq100 --pcf c4_p7_reset_async.pcf --json c4_p7_reset_async.json --asc c4_p7_reset_async.asc
icepack c4_p7_reset_async.asc c4_p7_reset_async.bin
iceprog c4_p7_reset_async.bin


command to install the suite (x64 for intel, darwin for arm)
download from https://github.com/YosysHQ/oss-cad-suite-build/releases

xattr -d com.apple.quarantine oss-cad-suite-darwin-*.tgz
tar xzf oss-cad-suite-darwin-*.tgz
source oss-cad-suite/environment
*/