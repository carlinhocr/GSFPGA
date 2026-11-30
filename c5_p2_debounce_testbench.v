module Debounce_Filter_TB ();
    reg r_Clk = 1'b0;
    reg r_Bouncy = 1'b0;
    always #2 r_Clk <= !r_Clk;

    Debounce_Filter #(.DEBOUNCE_LIMIT(4)) UUT
    (.i_Clk(r_Clk),
     .i_Bouncy(r_Bouncy),
     .o_Debounced(w_Debounced_Switch)
     );
    
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
        repeat(3) @(posedge r_Clk); //advance 3 clock cycles
        r_Bouncy <= 1'b1; // toggle value to 1
        @(posedge r_Clk); //advance 1 clock cycle
        r_Bouncy <= 1'b0; //simulate glitch
        @(posedge r_Clk);
        r_Bouncy <= 1'b1; //normalize output
        //Up until now nothing has to happen to the output
        //as we did not have a constant output for more than 4 clock cycles
        repeat(6) @(posedge r_Clk); //advance 6 clock cycles
        //in the middle of this we should hace the output to 1 as we had
        //more than 3 clock cycles with the output steady
        $display("Test Complete");
        $finish();
    end
endmodule
