module Debounce_Top (
    input i_Clk,
    input i_Switch_1,
    output o_LED_1
);

wire w_Debounced_Switch;
wire w_switch1_inverted = ~i_Switch_1;   // en el TANG el PMOD da 0 al apretar

//instantiate module 1 Debounce Filter
//tang has a 50mhz clock use 500000 for ice40 with 25mhz clock use 250000
Debounce_Filter #(.DEBOUNCE_LIMIT(500000)) Debounce_Inst
    (.i_Clk(i_Clk),
     .i_Bouncy(w_switch1_inverted),
     .o_Debounced(w_Debounced_Switch)
    );

//instantiate module 2 Led Togger
Led_Toggle Led_Toggle_Inst
    (.i_Clk(i_Clk),
     .i_Switch_1(w_Debounced_Switch),
     .o_LED_1(o_LED_1)
    );

endmodule


module Debounce_Filter #(parameter DEBOUNCE_LIMIT = 20) (
    input i_Clk,
    input i_Bouncy,
    output o_Debounced
);
    reg [$clog2(DEBOUNCE_LIMIT)-1:0] r_Count =0;
    reg r_State = 1'b0;
    always @(posedge i_Clk)
    begin
        if (i_Bouncy !== r_State && r_Count < DEBOUNCE_LIMIT - 1)
        begin
            r_Count <= r_Count + 1;
        end
        else if (r_Count == DEBOUNCE_LIMIT -1 )
        begin
            r_State <= i_Bouncy;
            r_Count <= 0;
        end
        else
        begin
            r_Count <= 0;
        end
    end

    assign o_Debounced = r_State;
endmodule

module Led_Toggle (
    input i_Clk,
    input i_Switch_1,
    output o_LED_1
);
    //reg de register van a ser losFlipFlops
    //los hago de 1 but de largo y les asigno el valor 0
    reg r_LED_1 =1'b0; 
    reg r_Switch_1 =1'b0; 
    
    //el always se ejecuta siempre que cambie la señal i_Clk
    //en este caso en el edge positivo o rising
    always @(posedge i_Clk) 
    begin
        //acá se crea el FlipFlop
        r_Switch_1 <= i_Switch_1;
        //si el input es cero y el valor regitrado del flipFlop
        //era una entonces toggle a la señal que representa al LED
        // en el and se crea una LUT para representar los valores
        //booleanos de la comparación
        if (i_Switch_1 == 1'b0 && r_Switch_1 == 1'b1)
        begin
            //acá se genera el segundo FlipFlop
            //el símbolo ~ es un NOT con lo cual
            // r_led_1 entre a una nueva LUT que invierte su valor
            //booleano y lo pone en el input del FlipFlop
            //pasa en dos momentos diferentes el leer el valor
            //y el reasignar el mismo
            r_LED_1 <= ~r_LED_1;
        end    
    end
    //asignamos la señal que representa al LED al output o_LED_1
    //en el tang el led arranca al revez asi que se corrige (active low)
    assign o_LED_1 = ~r_LED_1; 
endmodule

/*
command to compile and run for TANG

yosys -p "read_verilog c5_p2_debounce_tang.v; synth_gowin -top Debounce_Top -json c5_p2_debounce_tang.json"

nextpnr-himbaechel --json c5_p2_debounce_tang.json --write c5_p2_debounce_tang_pnr.json \
  --device GW5A-LV25MG121NES \
  --vopt family=GW5A-25A \
  --vopt cst=c5_p2_debounce_tang.cst \
  --vopt sspi_as_gpio \
  --freq 50

gowin_pack -d GW5A-25A --sspi_as_gpio -o c5_p2_debounce_tang.fs c5_p2_debounce_tang_pnr.json

//-f saves the program to flash instead of RAM

openFPGALoader -b tangprimer25k c5_p2_debounce_tang.fs -f 


command to install the suite (x64 for intel, darwin for arm)
download from https://github.com/YosysHQ/oss-cad-suite-build/releases

xattr -d com.apple.quarantine oss-cad-suite-darwin-*.tgz
tar xzf oss-cad-suite-darwin-*.tgz
source oss-cad-suite/environment
*/