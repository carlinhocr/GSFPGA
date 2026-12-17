module Demux_LFSR_Top (
    input i_Clk,
    input i_Switch_1,
    input i_Switch_2,
    output o_LED_1,
    output o_LED_2,
    output o_LED_3,
    output o_LED_4
);

    reg r_LFSR_Toggle = 1'b0;
    wire w_LFSR_Done;

    //instantiate the LSFR_22 module
    LSFR_23 LFSR_Inst (
        .i_Clk (i_Clk), //connect the i_ClK port to the signal in this module i_Clk 
        .o_LSFR_Data (), //leave empty do not connect
        .o_LSFR_Done (w_LFSR_Done)
    );

    always @(posedge i_Clk)
    begin
        if (w_LFSR_Done)
            r_LFSR_Toggle <= !r_LFSR_Toggle; //togle the signal
    end

    //instantiate the Demux_1_to_4 module
    Demux_1_to_4 Demux_Inst(
        .i_Data (r_LFSR_Toggle),
        .i_Sel0 (i_Switch_1), //connect the port i_Switch_1 to the signal i_Sel0
        .i_Sel1 (i_Switch_2),
        .o_Data0 (o_LED_1),
        .o_Data1 (o_LED_2),
        .o_Data2 (o_LED_3),
        .o_Data3 (o_LED_4)                        
    );

endmodule

//use 23 because the Tang clock is 50 Mhz

module LSFR_23 (
    input i_Clk,
    output [22:0] o_LSFR_Data,
    output        o_LSFR_Done
);

    reg [22:0] r_LSFR;
    wire w_XNOR;

    always @(posedge i_Clk)
    begin
        //asign the concatenaation of bits 1,0 and the wire w_NOR
        //to the bits 2,1,0 
        r_LSFR <= {r_LSFR[21:0] , w_XNOR};
    end

    //Los taps correctos para 23 bits son 23 y 18, o sea r_LFSR[22] y r_LFSR[17]
    assign w_XNOR = r_LSFR[22] ^~ r_LSFR[17];
    assign o_LSFR_Done = (r_LSFR == 23'd0);
    assign o_LSFR_Data = r_LSFR;
endmodule

module Demux_1_to_4 (
    input i_Data,
    input i_Sel0,
    input i_Sel1,
    output o_Data0,
    output o_Data1,
    output o_Data2,
    output o_Data3
);

    //invert all for the tang leds that turn on with zero
    assign o_Data0 = !(!i_Sel1 & !i_Sel0 ? i_Data : 1'b0); 
    assign o_Data1 = !(!i_Sel1 & i_Sel0  ? i_Data : 1'b0); 
    assign o_Data2 = !(i_Sel1  & !i_Sel0 ? i_Data : 1'b0);
    assign o_Data3 = !(i_Sel1  & i_Sel0  ? i_Data : 1'b0);   


endmodule

/*
command to compile and run for TANG

yosys -p "read_verilog c6_p6_Demux_LSFR_tang.v; synth_gowin -top Demux_LFSR_Top -json c6_p6_Demux_LSFR_tang.json"

nextpnr-himbaechel --json c6_p6_Demux_LSFR_tang.json --write c6_p6_Demux_LSFR_tang_pnr.json \
  --device GW5A-LV25MG121NES \
  --vopt family=GW5A-25A \
  --vopt cst=c6_p6_Demux_LSFR_tang.cst \
  --vopt sspi_as_gpio \
  --freq 50

gowin_pack -d GW5A-25A --sspi_as_gpio -o c6_p6_Demux_LSFR_tang.fs c6_p6_Demux_LSFR_tang_pnr.json

//-f saves the program to flash instead of RAM

openFPGALoader -b tangprimer25k c6_p6_Demux_LSFR_tang.fs -f 


command to install the suite (x64 for intel, darwin for arm)
download from https://github.com/YosysHQ/oss-cad-suite-build/releases

xattr -d com.apple.quarantine oss-cad-suite-darwin-*.tgz
tar xzf oss-cad-suite-darwin-*.tgz
source oss-cad-suite/environment
*/