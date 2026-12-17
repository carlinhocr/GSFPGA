module Demux_Counter_Top (
    input i_Clk,
    input i_Switch_1,
    input i_Switch_2,
    output o_LED_1,
    output o_LED_2,
    output o_LED_3,
    output o_LED_4
);

    localparam COUNT_LIMIT = 9000000;
    wire w_Counter_Toggle;

    //instantiate the LSFR_22 module
    Counter_And_Toggle #(.COUNT_LIMIT(COUNT_LIMIT)) Counter_And_Toggle_Inst
    (
        .i_Clk (i_Clk), //connect the i_ClK port to the signal in this module i_Clk 
        .i_Enable (1'b1), 
        .o_Toggle (w_Counter_Toggle)
    );


    //instantiate the Demux_1_to_4 module
    Demux_1_to_4 Demux_Inst(
        .i_Data (w_Counter_Toggle),
        .i_Sel0 (i_Switch_1), //connect the port i_Switch_1 to the signal i_Sel0
        .i_Sel1 (i_Switch_2),
        .o_Data0 (o_LED_1),
        .o_Data1 (o_LED_2),
        .o_Data2 (o_LED_3),
        .o_Data3 (o_LED_4)                        
    );

endmodule

//use 23 because the Tang clock is 50 Mhz

module Counter_And_Toggle #(parameter COUNT_LIMIT=10)
(
    input i_Clk,
    input i_Enable,
    output reg o_Toggle
);

    reg [$clog2(COUNT_LIMIT-1):0]r_Counter;

    always @(posedge i_Clk)
    begin
        if (i_Enable == 1'b1)
        begin
            if (r_Counter == (COUNT_LIMIT-1))
            begin
                o_Toggle <= !o_Toggle;
                r_Counter <= 0;
            end
            else
                r_Counter <= r_Counter +1;
        end
        else
            o_Toggle <= 1'b0;          
    end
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

yosys -p "read_verilog c6_p7_Demux_Counter_tang.v; synth_gowin -top Demux_Counter_Top -json c6_p7_Demux_Counter_tang.json"

nextpnr-himbaechel --json c6_p7_Demux_Counter_tang.json --write c6_p7_Demux_Counter_tang_pnr.json \
  --device GW5A-LV25MG121NES \
  --vopt family=GW5A-25A \
  --vopt cst=c6_p7_Demux_Counter_tang.cst \
  --vopt sspi_as_gpio \
  --freq 50

gowin_pack -d GW5A-25A --sspi_as_gpio -o c6_p7_Demux_Counter_tang.fs c6_p7_Demux_Counter_tang_pnr.json

//-f saves the program to flash instead of RAM

openFPGALoader -b tangprimer25k c6_p7_Demux_Counter_tang.fs -f 


command to install the suite (x64 for intel, darwin for arm)
download from https://github.com/YosysHQ/oss-cad-suite-build/releases

xattr -d com.apple.quarantine oss-cad-suite-darwin-*.tgz
tar xzf oss-cad-suite-darwin-*.tgz
source oss-cad-suite/environment
*/