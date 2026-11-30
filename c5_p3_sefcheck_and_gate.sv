//testbench for and gate exercise c3_p1_and_gate

module And_Gate_TB(); //no inputs or outputs declared

    reg r_In1, r_In2;
    wire w_Out;

    And_Gate UUT //instantiate an UUT with the name of the Verilog Module
    (
        .i_Switch_1(r_In1),     //we connect the inputs and outputs of the testbench to the verilog module
        .i_Switch_2(r_In2),
        .o_LED_1(w_Out)
    );

    initial begin
        $dumpfile("c5_p1_dump.vcd"); 
        $dumpvars;
        r_In1 <= 1'b0;
        r_In2 <= 1'b0;
        #10;
        assert (w_Out == 1'b0);
        r_In1 <= 1'b0;
        r_In2 <= 1'b1;
        #10;
        assert (w_Out == 1'b0);
        r_In1 <= 1'b1;
        r_In2 <= 1'b0;
        #10;
        assert (w_Out == 1'b0);
        r_In1 <= 1'b1;
        r_In2 <= 1'b1;
        #10;      
        //the following assert will fail, leave it on purpose to learn about asserts
        assert (w_Out == 1'b0);  
        // # ASSERT: Error: ASRT_0301 testbench.sv(35): 
        // Immediate assert condition (w_Out==1'b0) FAILED at time: 40ns, scope: And_Gate_TB

        $finish();
    end     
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