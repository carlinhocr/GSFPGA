module lfsr (
    input i_Clk
);

    reg [2:0] r_LSFR;
    wire w_XNOR;

    always @(posedge i_Clk)
    begin
        //asign the concatenaation of bits 1,0 and the wire w_NOR
        //to the bits 2,1,0 
        r_LSFR <= {r_LSFR[1:0] , w_XNOR};
    end

    assign w_XNOR = r_LSFR[2] ^~ r_LSFR[1];
endmodule

/*
command to compile and run for TANG

yosys -p "read_verilog c6_p5_lsfr_tang.v; synth_gowin -top lfsr -json c6_p5_lsfr_tang.json"

nextpnr-himbaechel --json c6_p5_lsfr_tang.json --write c6_p5_lsfr_tang_pnr.json \
  --device GW5A-LV25MG121NES \
  --vopt family=GW5A-25A \
  --vopt cst=c6_p5_lsfr_tang.cst \
  --vopt sspi_as_gpio \
  --freq 50

gowin_pack -d GW5A-25A --sspi_as_gpio -o c6_p5_lsfr_tang.fs c6_p5_lsfr_tang_pnr.json

//-f saves the program to flash instead of RAM

openFPGALoader -b tangprimer25k c6_p5_lsfr_tang.fs -f 


command to install the suite (x64 for intel, darwin for arm)
download from https://github.com/YosysHQ/oss-cad-suite-build/releases

xattr -d com.apple.quarantine oss-cad-suite-darwin-*.tgz
tar xzf oss-cad-suite-darwin-*.tgz
source oss-cad-suite/environment
*/